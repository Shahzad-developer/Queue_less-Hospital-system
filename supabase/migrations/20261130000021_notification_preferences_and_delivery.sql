-- Migration 021: Advanced Notifications, User Preferences, Delivery Tracking, and Lifecycle Triggers

-- 1. Extend notification_type ENUM
ALTER TYPE public.notification_type ADD VALUE IF NOT EXISTS 'service_started';
ALTER TYPE public.notification_type ADD VALUE IF NOT EXISTS 'service_completed';
ALTER TYPE public.notification_type ADD VALUE IF NOT EXISTS 'ticket_noshow';
ALTER TYPE public.notification_type ADD VALUE IF NOT EXISTS 'queue_paused';
ALTER TYPE public.notification_type ADD VALUE IF NOT EXISTS 'queue_resumed';
ALTER TYPE public.notification_type ADD VALUE IF NOT EXISTS 'queue_closed';
ALTER TYPE public.notification_type ADD VALUE IF NOT EXISTS 'announcement';
ALTER TYPE public.notification_type ADD VALUE IF NOT EXISTS 'security_alert';

-- 2. Extend delivery_status ENUM
ALTER TYPE public.delivery_status ADD VALUE IF NOT EXISTS 'queued';
ALTER TYPE public.delivery_status ADD VALUE IF NOT EXISTS 'sent_to_fcm';
ALTER TYPE public.delivery_status ADD VALUE IF NOT EXISTS 'invalid_token';

-- 3. Extend existing public.notifications table with read tracking, priority, and rich metadata
ALTER TABLE public.notifications
    ADD COLUMN IF NOT EXISTS is_read BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS read_at TIMESTAMPTZ,
    ADD COLUMN IF NOT EXISTS metadata JSONB DEFAULT '{}'::jsonb,
    ADD COLUMN IF NOT EXISTS priority TEXT NOT NULL DEFAULT 'normal' CHECK (priority IN ('low', 'normal', 'high', 'urgent'));

-- 4. Create User Notification Preferences table
CREATE TABLE IF NOT EXISTS public.user_notification_preferences (
    user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    queue_status_alerts BOOLEAN NOT NULL DEFAULT TRUE,
    ticket_called_alerts BOOLEAN NOT NULL DEFAULT TRUE,
    waiting_time_alerts BOOLEAN NOT NULL DEFAULT TRUE,
    hospital_announcements BOOLEAN NOT NULL DEFAULT TRUE,
    general_alerts BOOLEAN NOT NULL DEFAULT TRUE,
    push_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    email_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    sms_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Create Notification Delivery Attempts table (Tracking delivery history, retries, and errors)
CREATE TABLE IF NOT EXISTS public.notification_delivery_attempts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    notification_id UUID NOT NULL REFERENCES public.notifications(id) ON DELETE CASCADE,
    channel TEXT NOT NULL CHECK (channel IN ('fcm', 'apns', 'email', 'sms', 'in_app')),
    status TEXT NOT NULL CHECK (status IN ('created', 'queued', 'sent_to_fcm', 'delivered', 'failed', 'invalid_token')),
    attempt_number INT NOT NULL DEFAULT 1,
    error_message TEXT,
    response_payload JSONB,
    attempted_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Create Notification Templates table
CREATE TABLE IF NOT EXISTS public.notification_templates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    template_key TEXT NOT NULL UNIQUE,
    title_template TEXT NOT NULL,
    body_template TEXT NOT NULL,
    channel TEXT NOT NULL DEFAULT 'push',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Insert Default Reusable Notification Templates
INSERT INTO public.notification_templates (template_key, title_template, body_template)
VALUES
    ('ticket_created', 'Your Queue Ticket Is Confirmed', 'Your ticket {{ticket_number}} has been created at {{hospital_name}}. Current position: {{queue_position}}.'),
    ('ticket_called', 'It''s Your Turn!', 'Please proceed to {{counter_name}}. Your ticket number is {{ticket_number}}.'),
    ('turn_approaching', 'Turn Approaching', 'You are next in line for {{service_name}} at {{hospital_name}}. Please stay near the waiting area.'),
    ('service_started', 'Service Started', 'Your consultation at {{counter_name}} has commenced.'),
    ('service_completed', 'Service Completed', 'Your visit at {{hospital_name}} has been completed. Thank you for using QueueLess.'),
    ('queue_delayed', 'Waiting Time Updated', 'Your estimated waiting time at {{hospital_name}} is now {{estimated_wait}} minutes.'),
    ('ticket_cancelled', 'Ticket Cancelled', 'Your ticket {{ticket_number}} has been cancelled.'),
    ('ticket_noshow', 'Missed Queue Turn', 'Your ticket {{ticket_number}} was marked as absent. Please visit the triage desk to rejoin.'),
    ('queue_paused', 'Queue Temporarily Paused', 'The queue for {{service_name}} has been briefly paused by staff. We will resume shortly.')
ON CONFLICT (template_key) DO NOTHING;

-- 7. Performance & Query Indexes
CREATE INDEX IF NOT EXISTS idx_notifications_user_read ON public.notifications(user_id, is_read);
CREATE INDEX IF NOT EXISTS idx_notifications_business ON public.notifications(business_id) WHERE business_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_delivery_attempts_notification ON public.notification_delivery_attempts(notification_id);
CREATE INDEX IF NOT EXISTS idx_delivery_attempts_status ON public.notification_delivery_attempts(status);
CREATE INDEX IF NOT EXISTS idx_device_tokens_active_user ON public.device_tokens(user_id, is_active);

-- 8. Enable Row Level Security
ALTER TABLE public.user_notification_preferences ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notification_delivery_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notification_templates ENABLE ROW LEVEL SECURITY;

-- 9. RLS Policies
-- Preferences: Users manage their own preferences
CREATE POLICY preferences_user_select ON public.user_notification_preferences
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY preferences_user_insert ON public.user_notification_preferences
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY preferences_user_update ON public.user_notification_preferences
    FOR UPDATE USING (auth.uid() = user_id);

-- Templates: Authenticated users can read templates
CREATE POLICY templates_select ON public.notification_templates
    FOR SELECT USING (is_active = TRUE);

-- Delivery attempts: Read-only for platform admins and business staff
CREATE POLICY delivery_attempts_select ON public.notification_delivery_attempts
    FOR SELECT USING (
        public.is_platform_admin(auth.uid()) OR
        EXISTS (
            SELECT 1 FROM public.notifications n
            WHERE n.id = notification_id
              AND (
                  n.user_id = auth.uid() OR
                  (n.business_id IS NOT NULL AND public.is_business_member(n.business_id, auth.uid(), 'staff'))
              )
        )
    );

-- Allow users to update is_read status on their own notifications
DROP POLICY IF EXISTS notifications_update_user ON public.notifications;
CREATE POLICY notifications_update_user ON public.notifications
    FOR UPDATE USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- 10. RPC: Register Device Token (Idempotent upsert across platforms)
CREATE OR REPLACE FUNCTION public.register_device_token(
    p_device_token TEXT,
    p_platform TEXT
)
RETURNS UUID AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_token_id UUID;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required.';
    END IF;

    IF p_platform NOT IN ('android', 'ios', 'web') THEN
        RAISE EXCEPTION 'Invalid platform. Allowed values: android, ios, web';
    END IF;

    INSERT INTO public.device_tokens (user_id, device_token, platform, is_active, last_seen_at)
    VALUES (v_user_id, trim(p_device_token), p_platform, TRUE, NOW())
    ON CONFLICT (user_id, device_token) DO UPDATE
        SET is_active = TRUE,
            platform = EXCLUDED.platform,
            last_seen_at = NOW()
    RETURNING id INTO v_token_id;

    RETURN v_token_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 11. RPC: Remove Device Token (Mark inactive upon sign-out)
CREATE OR REPLACE FUNCTION public.remove_device_token(p_device_token TEXT)
RETURNS BOOLEAN AS $$
DECLARE
    v_user_id UUID := auth.uid();
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required.';
    END IF;

    UPDATE public.device_tokens
    SET is_active = FALSE,
        last_seen_at = NOW()
    WHERE user_id = v_user_id AND device_token = trim(p_device_token);

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 12. RPC: Mark Notification as Read
CREATE OR REPLACE FUNCTION public.mark_notification_read(p_notification_id UUID)
RETURNS BOOLEAN AS $$
DECLARE
    v_user_id UUID := auth.uid();
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required.';
    END IF;

    UPDATE public.notifications
    SET is_read = TRUE,
        read_at = NOW()
    WHERE id = p_notification_id AND user_id = v_user_id;

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 13. RPC: Mark All Notifications as Read
CREATE OR REPLACE FUNCTION public.mark_all_notifications_read()
RETURNS INT AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_updated_count INT;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required.';
    END IF;

    WITH updated AS (
        UPDATE public.notifications
        SET is_read = TRUE,
            read_at = NOW()
        WHERE user_id = v_user_id AND is_read = FALSE
        RETURNING id
    )
    SELECT COUNT(*) INTO v_updated_count FROM updated;

    RETURN v_updated_count;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 14. RPC: Get Unread Notification Count
CREATE OR REPLACE FUNCTION public.get_unread_notification_count()
RETURNS INT AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_count INT;
BEGIN
    IF v_user_id IS NULL THEN
        RETURN 0;
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM public.notifications
    WHERE user_id = v_user_id AND is_read = FALSE;

    RETURN COALESCE(v_count, 0);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 15. RPC: Get User Notification Preferences (Auto-creates default if not yet existing)
CREATE OR REPLACE FUNCTION public.get_user_notification_preferences()
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_prefs RECORD;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required.';
    END IF;

    SELECT * INTO v_prefs FROM public.user_notification_preferences WHERE user_id = v_user_id;

    IF v_prefs IS NULL THEN
        INSERT INTO public.user_notification_preferences (user_id)
        VALUES (v_user_id)
        RETURNING * INTO v_prefs;
    END IF;

    RETURN to_jsonb(v_prefs);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 16. RPC: Update User Notification Preferences
CREATE OR REPLACE FUNCTION public.update_user_notification_preferences(
    p_queue_status BOOLEAN DEFAULT TRUE,
    p_ticket_called BOOLEAN DEFAULT TRUE,
    p_waiting_time BOOLEAN DEFAULT TRUE,
    p_announcements BOOLEAN DEFAULT TRUE,
    p_general BOOLEAN DEFAULT TRUE,
    p_push_enabled BOOLEAN DEFAULT TRUE,
    p_email_enabled BOOLEAN DEFAULT FALSE,
    p_sms_enabled BOOLEAN DEFAULT FALSE
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_updated RECORD;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required.';
    END IF;

    INSERT INTO public.user_notification_preferences (
        user_id,
        queue_status_alerts,
        ticket_called_alerts,
        waiting_time_alerts,
        hospital_announcements,
        general_alerts,
        push_enabled,
        email_enabled,
        sms_enabled,
        updated_at
    ) VALUES (
        v_user_id,
        p_queue_status,
        p_ticket_called,
        p_waiting_time,
        p_announcements,
        p_general,
        p_push_enabled,
        p_email_enabled,
        p_sms_enabled,
        NOW()
    )
    ON CONFLICT (user_id) DO UPDATE
        SET queue_status_alerts = EXCLUDED.queue_status_alerts,
            ticket_called_alerts = EXCLUDED.ticket_called_alerts,
            waiting_time_alerts = EXCLUDED.waiting_time_alerts,
            hospital_announcements = EXCLUDED.hospital_announcements,
            general_alerts = EXCLUDED.general_alerts,
            push_enabled = EXCLUDED.push_enabled,
            email_enabled = EXCLUDED.email_enabled,
            sms_enabled = EXCLUDED.sms_enabled,
            updated_at = NOW()
    RETURNING * INTO v_updated;

    RETURN to_jsonb(v_updated);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 17. RPC: Create Queue Notification (Internal / Security Definer)
-- Checks recipient notification preferences before inserting
CREATE OR REPLACE FUNCTION public.create_queue_notification(
    p_user_id UUID,
    p_business_id UUID,
    p_ticket_id UUID,
    p_notification_type public.notification_type,
    p_title TEXT,
    p_body TEXT,
    p_metadata JSONB DEFAULT '{}'::jsonb,
    p_priority TEXT DEFAULT 'normal'
)
RETURNS UUID AS $$
DECLARE
    v_prefs RECORD;
    v_notification_id UUID;
    v_should_send BOOLEAN := TRUE;
BEGIN
    -- Check user preferences
    SELECT * INTO v_prefs FROM public.user_notification_preferences WHERE user_id = p_user_id;
    IF v_prefs IS NOT NULL THEN
        IF p_notification_type IN ('ticket_created', 'queue_paused', 'queue_resumed', 'queue_closed') AND NOT v_prefs.queue_status_alerts THEN
            v_should_send := FALSE;
        ELSIF p_notification_type IN ('ticket_called', 'turn_approaching') AND NOT v_prefs.ticket_called_alerts THEN
            v_should_send := FALSE;
        ELSIF p_notification_type = 'queue_delayed' AND NOT v_prefs.waiting_time_alerts THEN
            v_should_send := FALSE;
        ELSIF p_notification_type = 'announcement' AND NOT v_prefs.hospital_announcements THEN
            v_should_send := FALSE;
        ELSIF p_notification_type = 'security_alert' AND NOT v_prefs.general_alerts THEN
            v_should_send := FALSE;
        END IF;
    END IF;

    -- In-app notification record is preserved for history
    INSERT INTO public.notifications (
        user_id,
        business_id,
        ticket_id,
        title,
        body,
        notification_type,
        delivery_status,
        metadata,
        priority
    ) VALUES (
        p_user_id,
        p_business_id,
        p_ticket_id,
        p_title,
        p_body,
        p_notification_type,
        CASE WHEN v_should_send THEN 'pending'::public.delivery_status ELSE 'delivered'::public.delivery_status END,
        p_metadata,
        p_priority
    )
    RETURNING id INTO v_notification_id;

    -- Record initial delivery attempt if push enabled
    IF v_should_send THEN
        INSERT INTO public.notification_delivery_attempts (
            notification_id,
            channel,
            status,
            attempt_number
        ) VALUES (
            v_notification_id,
            'fcm',
            'queued',
            1
        );
    END IF;

    RETURN v_notification_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 18. Update RPC call_next_customer to automatically trigger push notification
CREATE OR REPLACE FUNCTION public.call_next_customer(
    p_business_id UUID,
    p_counter_id UUID,
    p_queue_id UUID DEFAULT NULL
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_counter RECORD;
    v_ticket RECORD;
    v_biz_name TEXT;
BEGIN
    IF NOT public.is_business_member(p_business_id, v_user_id, 'staff') THEN
        RAISE EXCEPTION 'Unauthorized: only active counter staff can call customers.';
    END IF;

    SELECT * INTO v_counter FROM public.counters
    WHERE id = p_counter_id AND business_id = p_business_id
    FOR UPDATE;

    IF v_counter IS NULL THEN
        RAISE EXCEPTION 'Counter not found or belongs to another hospital.';
    END IF;

    IF v_counter.status = 'paused' THEN
        RAISE EXCEPTION 'Counter is currently paused.';
    END IF;

    SELECT name INTO v_biz_name FROM public.businesses WHERE id = p_business_id;

    -- Concurrency-safe selection using FOR UPDATE SKIP LOCKED
    IF p_queue_id IS NOT NULL THEN
        SELECT * INTO v_ticket
        FROM public.queue_tickets
        WHERE business_id = p_business_id
          AND queue_id = p_queue_id
          AND status = 'waiting'
        ORDER BY queue_position_number ASC
        LIMIT 1
        FOR UPDATE SKIP LOCKED;
    ELSE
        SELECT * INTO v_ticket
        FROM public.queue_tickets
        WHERE business_id = p_business_id
          AND status = 'waiting'
        ORDER BY queue_position_number ASC
        LIMIT 1
        FOR UPDATE SKIP LOCKED;
    END IF;

    IF v_ticket IS NULL THEN
        RETURN jsonb_build_object('success', false, 'message', 'No waiting customers in queue.');
    END IF;

    UPDATE public.queue_tickets
    SET status = 'called',
        counter_id = p_counter_id,
        served_by_user_id = v_user_id,
        called_at = NOW(),
        updated_at = NOW()
    WHERE id = v_ticket.id;

    UPDATE public.counters
    SET assigned_staff_id = v_user_id,
        updated_at = NOW()
    WHERE id = p_counter_id;

    INSERT INTO public.ticket_events (
        business_id, ticket_id, actor_user_id, previous_status, new_status, event_type, notes
    ) VALUES (
        p_business_id, v_ticket.id, v_user_id, 'waiting', 'called', 'call',
        'Called to ' || v_counter.name
    );

    -- Trigger Automatic Push & In-App Notification
    PERFORM public.create_queue_notification(
        v_ticket.customer_id,
        p_business_id,
        v_ticket.id,
        'ticket_called'::public.notification_type,
        'It''s Your Turn!',
        'Please proceed to ' || v_counter.name || '. Your ticket number is ' || v_ticket.ticket_number || '.',
        jsonb_build_object(
            'ticket_id', v_ticket.id,
            'ticket_number', v_ticket.ticket_number,
            'counter_id', p_counter_id,
            'counter_name', v_counter.name,
            'hospital_name', v_biz_name
        ),
        'urgent'
    );

    RETURN jsonb_build_object(
        'success', true,
        'ticket_id', v_ticket.id,
        'ticket_number', v_ticket.ticket_number,
        'counter_id', p_counter_id,
        'counter_name', v_counter.name,
        'customer_id', v_ticket.customer_id
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 19. Add notifications & user_notification_preferences to Supabase Realtime publication
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.notifications;
        ALTER PUBLICATION supabase_realtime ADD TABLE public.user_notification_preferences;
    END IF;
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;
