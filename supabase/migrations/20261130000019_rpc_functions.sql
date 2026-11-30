-- Migration 019: Secure PostgreSQL RPC Functions

-- 1. create_business
CREATE OR REPLACE FUNCTION public.create_business(
    p_name TEXT,
    p_slug TEXT,
    p_business_type public.business_type,
    p_address TEXT,
    p_latitude DOUBLE PRECISION,
    p_longitude DOUBLE PRECISION,
    p_phone TEXT DEFAULT NULL,
    p_email TEXT DEFAULT NULL,
    p_website TEXT DEFAULT NULL,
    p_timezone TEXT DEFAULT 'UTC'
)
RETURNS UUID AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_business_id UUID;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required to create a business.';
    END IF;

    IF p_name IS NULL OR length(trim(p_name)) < 2 THEN
        RAISE EXCEPTION 'Business name must be at least 2 characters.';
    END IF;

    IF p_slug IS NULL OR length(trim(p_slug)) < 2 THEN
        RAISE EXCEPTION 'Business slug must be at least 2 characters.';
    END IF;

    INSERT INTO public.businesses (
        name, slug, business_type, address, latitude, longitude,
        phone, email, website, timezone, verification_status, is_active
    ) VALUES (
        trim(p_name), lower(trim(p_slug)), p_business_type, trim(p_address),
        p_latitude, p_longitude, p_phone, p_email, p_website, p_timezone,
        'pending', TRUE
    )
    RETURNING id INTO v_business_id;

    -- Automatically assign creator as Owner
    INSERT INTO public.business_members (business_id, user_id, role, status)
    VALUES (v_business_id, v_user_id, 'owner', 'active');

    -- Log audit event
    INSERT INTO public.audit_logs (business_id, actor_user_id, action, entity_type, entity_id, metadata)
    VALUES (v_business_id, v_user_id, 'business_created', 'business', v_business_id, jsonb_build_object('name', p_name, 'slug', p_slug));

    RETURN v_business_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 2. invite_business_member
CREATE OR REPLACE FUNCTION public.invite_business_member(
    p_business_id UUID,
    p_email TEXT,
    p_role public.business_role
)
RETURNS UUID AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_invitation_id UUID;
    v_token_hash TEXT;
BEGIN
    IF NOT public.is_business_member(p_business_id, v_user_id, 'manager') THEN
        RAISE EXCEPTION 'Only owners and managers can invite new members.';
    END IF;

    -- Managers cannot invite owners
    IF p_role = 'owner' AND NOT public.is_business_member(p_business_id, v_user_id, 'owner') THEN
        RAISE EXCEPTION 'Only owners can transfer or grant owner roles.';
    END IF;

    v_token_hash := encode(digest(p_business_id::text || p_email || now()::text || gen_random_uuid()::text, 'sha256'), 'hex');

    INSERT INTO public.business_invitations (
        business_id, invited_email, role, invitation_token_hash, expires_at, invited_by
    ) VALUES (
        p_business_id, lower(trim(p_email)), p_role, v_token_hash, NOW() + INTERVAL '7 days', v_user_id
    )
    RETURNING id INTO v_invitation_id;

    INSERT INTO public.audit_logs (business_id, actor_user_id, action, entity_type, entity_id, metadata)
    VALUES (p_business_id, v_user_id, 'member_invited', 'business_invitation', v_invitation_id, jsonb_build_object('email', p_email, 'role', p_role));

    RETURN v_invitation_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 3. accept_business_invitation
CREATE OR REPLACE FUNCTION public.accept_business_invitation(
    p_invitation_token_hash TEXT
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_inv RECORD;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required to accept invitation.';
    END IF;

    SELECT * INTO v_inv
    FROM public.business_invitations
    WHERE invitation_token_hash = p_invitation_token_hash
      AND accepted_at IS NULL
      AND expires_at > NOW();

    IF v_inv IS NULL THEN
        RAISE EXCEPTION 'Invalid, expired, or already accepted invitation.';
    END IF;

    INSERT INTO public.business_members (business_id, user_id, role, status)
    VALUES (v_inv.business_id, v_user_id, v_inv.role, 'active')
    ON CONFLICT (business_id, user_id) DO UPDATE
    SET role = EXCLUDED.role, status = 'active', updated_at = NOW();

    UPDATE public.business_invitations
    SET accepted_at = NOW()
    WHERE id = v_inv.id;

    INSERT INTO public.audit_logs (business_id, actor_user_id, action, entity_type, entity_id, metadata)
    VALUES (v_inv.business_id, v_user_id, 'invitation_accepted', 'business_member', v_user_id, jsonb_build_object('role', v_inv.role));

    RETURN jsonb_build_object('success', true, 'business_id', v_inv.business_id, 'role', v_inv.role);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 4. create_department
CREATE OR REPLACE FUNCTION public.create_department(
    p_business_id UUID,
    p_name TEXT,
    p_description TEXT DEFAULT NULL
)
RETURNS UUID AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_dept_id UUID;
BEGIN
    IF NOT public.is_business_member(p_business_id, v_user_id, 'manager') THEN
        RAISE EXCEPTION 'Only managers and owners can create departments.';
    END IF;

    INSERT INTO public.departments (business_id, name, description)
    VALUES (p_business_id, trim(p_name), p_description)
    RETURNING id INTO v_dept_id;

    RETURN v_dept_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 5. create_service
CREATE OR REPLACE FUNCTION public.create_service(
    p_business_id UUID,
    p_department_id UUID,
    p_name TEXT,
    p_description TEXT DEFAULT NULL,
    p_estimated_service_minutes INT DEFAULT 15
)
RETURNS UUID AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_svc_id UUID;
BEGIN
    IF NOT public.is_business_member(p_business_id, v_user_id, 'manager') THEN
        RAISE EXCEPTION 'Only managers and owners can create services.';
    END IF;

    INSERT INTO public.services (business_id, department_id, name, description, estimated_service_minutes)
    VALUES (p_business_id, p_department_id, trim(p_name), p_description, COALESCE(p_estimated_service_minutes, 15))
    RETURNING id INTO v_svc_id;

    RETURN v_svc_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 6. create_counter
CREATE OR REPLACE FUNCTION public.create_counter(
    p_business_id UUID,
    p_department_id UUID,
    p_name TEXT,
    p_counter_number TEXT
)
RETURNS UUID AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_counter_id UUID;
BEGIN
    IF NOT public.is_business_member(p_business_id, v_user_id, 'manager') THEN
        RAISE EXCEPTION 'Only managers and owners can configure counters.';
    END IF;

    INSERT INTO public.counters (business_id, department_id, name, counter_number)
    VALUES (p_business_id, p_department_id, trim(p_name), trim(p_counter_number))
    RETURNING id INTO v_counter_id;

    RETURN v_counter_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 7. assign_counter_staff
CREATE OR REPLACE FUNCTION public.assign_counter_staff(
    p_business_id UUID,
    p_counter_id UUID,
    p_staff_user_id UUID
)
RETURNS BOOLEAN AS $$
DECLARE
    v_user_id UUID := auth.uid();
BEGIN
    IF NOT public.is_business_member(p_business_id, v_user_id, 'manager') THEN
        RAISE EXCEPTION 'Only managers and owners can assign counter staff.';
    END IF;

    IF NOT public.is_business_member(p_business_id, p_staff_user_id, 'staff') THEN
        RAISE EXCEPTION 'Target user is not an active staff member of this business.';
    END IF;

    INSERT INTO public.counter_staff (business_id, counter_id, staff_user_id)
    VALUES (p_business_id, p_counter_id, p_staff_user_id)
    ON CONFLICT (counter_id, staff_user_id) DO NOTHING;

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 8. create_queue
CREATE OR REPLACE FUNCTION public.create_queue(
    p_business_id UUID,
    p_department_id UUID,
    p_service_id UUID,
    p_counter_id UUID DEFAULT NULL,
    p_queue_name TEXT DEFAULT NULL,
    p_prefix TEXT DEFAULT 'A'
)
RETURNS UUID AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_tz TEXT;
    v_local_date DATE;
    v_queue_id UUID;
    v_svc_name TEXT;
    v_est_min INT;
BEGIN
    IF NOT public.is_business_member(p_business_id, v_user_id, 'manager') THEN
        RAISE EXCEPTION 'Only managers and owners can create queues.';
    END IF;

    SELECT timezone INTO v_tz FROM public.businesses WHERE id = p_business_id;
    v_local_date := (NOW() AT TIME ZONE COALESCE(v_tz, 'UTC'))::DATE;

    SELECT name, estimated_service_minutes INTO v_svc_name, v_est_min
    FROM public.services WHERE id = p_service_id AND business_id = p_business_id;

    IF v_svc_name IS NULL THEN
        RAISE EXCEPTION 'Specified service does not exist in this business.';
    END IF;

    INSERT INTO public.queues (
        business_id, department_id, service_id, counter_id, queue_date,
        queue_name, prefix, current_ticket_number, daily_counter,
        average_service_minutes, status
    ) VALUES (
        p_business_id, p_department_id, p_service_id, p_counter_id, v_local_date,
        COALESCE(p_queue_name, v_svc_name || ' Queue'), UPPER(trim(p_prefix)),
        0, 0, COALESCE(v_est_min, 15), 'active'
    )
    ON CONFLICT (service_id, queue_date) DO UPDATE
    SET status = 'active', updated_at = NOW()
    RETURNING id INTO v_queue_id;

    RETURN v_queue_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 9. join_queue (Concurrency-safe atomic ticket generation)
CREATE OR REPLACE FUNCTION public.join_queue(
    p_queue_id UUID,
    p_idempotency_key TEXT DEFAULT NULL
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_queue RECORD;
    v_new_counter INT;
    v_ticket_num TEXT;
    v_ticket_id UUID;
    v_existing_ticket RECORD;
    v_waiting_ahead INT;
    v_est_wait INT;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required to join a queue.';
    END IF;

    -- Check for existing active ticket in this queue
    SELECT * INTO v_existing_ticket
    FROM public.queue_tickets
    WHERE queue_id = p_queue_id
      AND customer_id = v_user_id
      AND status IN ('waiting', 'called', 'serving');

    IF v_existing_ticket IS NOT NULL THEN
        RAISE EXCEPTION 'You already have an active ticket (%s) in this queue.', v_existing_ticket.ticket_number;
    END IF;

    -- Check idempotency
    IF p_idempotency_key IS NOT NULL THEN
        SELECT * INTO v_existing_ticket
        FROM public.queue_tickets
        WHERE queue_id = p_queue_id AND idempotency_key = p_idempotency_key;

        IF v_existing_ticket IS NOT NULL THEN
            RETURN to_jsonb(v_existing_ticket);
        END IF;
    END IF;

    -- Lock the queue row for atomic sequence generation
    SELECT * INTO v_queue
    FROM public.queues
    WHERE id = p_queue_id
    FOR UPDATE;

    IF v_queue IS NULL THEN
        RAISE EXCEPTION 'Queue not found.';
    END IF;

    IF v_queue.status != 'active' THEN
        RAISE EXCEPTION 'Queue is currently % and not accepting new patients.', v_queue.status;
    END IF;

    v_new_counter := v_queue.daily_counter + 1;
    v_ticket_num := v_queue.prefix || '-' || LPAD(v_new_counter::TEXT, 3, '0');

    -- Count patients waiting ahead
    SELECT COUNT(*) INTO v_waiting_ahead
    FROM public.queue_tickets
    WHERE queue_id = p_queue_id AND status = 'waiting';

    v_est_wait := (v_waiting_ahead + 1) * v_queue.average_service_minutes;

    -- Update queue sequence counters
    UPDATE public.queues
    SET daily_counter = v_new_counter,
        updated_at = NOW()
    WHERE id = p_queue_id;

    -- Insert ticket
    INSERT INTO public.queue_tickets (
        business_id, queue_id, customer_id, ticket_number,
        queue_position_number, status, estimated_wait_minutes,
        idempotency_key, joined_at
    ) VALUES (
        v_queue.business_id, p_queue_id, v_user_id, v_ticket_num,
        v_new_counter, 'waiting', v_est_wait,
        p_idempotency_key, NOW()
    )
    RETURNING id INTO v_ticket_id;

    -- Audit event
    INSERT INTO public.ticket_events (
        business_id, ticket_id, actor_user_id, previous_status, new_status, event_type, notes
    ) VALUES (
        v_queue.business_id, v_ticket_id, v_user_id, NULL, 'waiting', 'joined', 'Customer joined virtual queue'
    );

    RETURN jsonb_build_object(
        'ticket_id', v_ticket_id,
        'ticket_number', v_ticket_num,
        'position', v_waiting_ahead + 1,
        'estimated_wait_minutes', v_est_wait,
        'status', 'waiting'
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 10. get_ticket_status
CREATE OR REPLACE FUNCTION public.get_ticket_status(p_ticket_id UUID)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_ticket RECORD;
    v_waiting_ahead INT;
BEGIN
    SELECT qt.*, q.queue_name, b.name as hospital_name, c.name as counter_name
    INTO v_ticket
    FROM public.queue_tickets qt
    JOIN public.queues q ON q.id = qt.queue_id
    JOIN public.businesses b ON b.id = qt.business_id
    LEFT JOIN public.counters c ON c.id = qt.counter_id
    WHERE qt.id = p_ticket_id;

    IF v_ticket IS NULL THEN
        RAISE EXCEPTION 'Ticket not found.';
    END IF;

    IF v_ticket.customer_id != v_user_id AND NOT public.is_business_member(v_ticket.business_id, v_user_id, 'staff') THEN
        RAISE EXCEPTION 'Unauthorized to view this ticket.';
    END IF;

    IF v_ticket.status = 'waiting' THEN
        SELECT COUNT(*) INTO v_waiting_ahead
        FROM public.queue_tickets
        WHERE queue_id = v_ticket.queue_id
          AND status = 'waiting'
          AND queue_position_number < v_ticket.queue_position_number;
    ELSE
        v_waiting_ahead := 0;
    END IF;

    RETURN jsonb_build_object(
        'ticket_id', v_ticket.id,
        'ticket_number', v_ticket.ticket_number,
        'status', v_ticket.status,
        'hospital_name', v_ticket.hospital_name,
        'queue_name', v_ticket.queue_name,
        'counter_name', v_ticket.counter_name,
        'waiting_ahead', v_waiting_ahead,
        'estimated_wait_minutes', v_ticket.estimated_wait_minutes,
        'joined_at', v_ticket.joined_at,
        'called_at', v_ticket.called_at,
        'serving_started_at', v_ticket.serving_started_at,
        'completed_at', v_ticket.completed_at
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 11. get_queue_position
CREATE OR REPLACE FUNCTION public.get_queue_position(p_ticket_id UUID)
RETURNS INT AS $$
DECLARE
    v_ticket RECORD;
    v_pos INT;
BEGIN
    SELECT * INTO v_ticket FROM public.queue_tickets WHERE id = p_ticket_id;
    IF v_ticket IS NULL OR v_ticket.status != 'waiting' THEN
        RETURN 0;
    END IF;

    SELECT COUNT(*) + 1 INTO v_pos
    FROM public.queue_tickets
    WHERE queue_id = v_ticket.queue_id
      AND status = 'waiting'
      AND queue_position_number < v_ticket.queue_position_number;

    RETURN v_pos;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 12. call_next_customer (Concurrency-safe staff desk call)
CREATE OR REPLACE FUNCTION public.call_next_customer(
    p_business_id UUID,
    p_counter_id UUID,
    p_queue_id UUID
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_target_ticket_id UUID;
    v_ticket RECORD;
BEGIN
    IF NOT public.is_business_member(p_business_id, v_user_id, 'staff') THEN
        RAISE EXCEPTION 'Only authorized hospital staff can call next customers.';
    END IF;

    -- Concurrency lock: grab the oldest waiting ticket safely
    SELECT id INTO v_target_ticket_id
    FROM public.queue_tickets
    WHERE queue_id = p_queue_id
      AND status = 'waiting'
    ORDER BY queue_position_number ASC
    FOR UPDATE SKIP LOCKED
    LIMIT 1;

    IF v_target_ticket_id IS NULL THEN
        RETURN jsonb_build_object('success', false, 'message', 'No waiting customers in this queue.');
    END IF;

    UPDATE public.queue_tickets
    SET status = 'called',
        counter_id = p_counter_id,
        served_by_user_id = v_user_id,
        called_at = NOW(),
        updated_at = NOW()
    WHERE id = v_target_ticket_id
    RETURNING * INTO v_ticket;

    -- Update queue's current served pointer
    UPDATE public.queues
    SET current_ticket_number = v_ticket.queue_position_number,
        updated_at = NOW()
    WHERE id = p_queue_id;

    -- Audit event
    INSERT INTO public.ticket_events (
        business_id, ticket_id, actor_user_id, previous_status, new_status, event_type, notes
    ) VALUES (
        p_business_id, v_ticket.id, v_user_id, 'waiting', 'called', 'called', 'Called by counter staff'
    );

    -- Dispatch notification record for FCM delivery
    INSERT INTO public.notifications (
        user_id, business_id, ticket_id, title, body, notification_type, delivery_status
    ) VALUES (
        v_ticket.customer_id, p_business_id, v_ticket.id,
        'Your Turn has Arrived!',
        'Ticket ' || v_ticket.ticket_number || ' has been called to Counter.',
        'ticket_called', 'pending'
    );

    RETURN jsonb_build_object(
        'success', true,
        'ticket_id', v_ticket.id,
        'ticket_number', v_ticket.ticket_number,
        'customer_id', v_ticket.customer_id,
        'counter_id', p_counter_id,
        'status', 'called'
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 13. start_serving
CREATE OR REPLACE FUNCTION public.start_serving(p_ticket_id UUID)
RETURNS BOOLEAN AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_ticket RECORD;
BEGIN
    SELECT * INTO v_ticket FROM public.queue_tickets WHERE id = p_ticket_id FOR UPDATE;

    IF v_ticket IS NULL THEN
        RAISE EXCEPTION 'Ticket not found.';
    END IF;

    IF NOT public.is_business_member(v_ticket.business_id, v_user_id, 'staff') THEN
        RAISE EXCEPTION 'Unauthorized.';
    END IF;

    IF v_ticket.status != 'called' THEN
        RAISE EXCEPTION 'Cannot start serving ticket with status % (must be called first).', v_ticket.status;
    END IF;

    UPDATE public.queue_tickets
    SET status = 'serving',
        serving_started_at = NOW(),
        updated_at = NOW()
    WHERE id = p_ticket_id;

    INSERT INTO public.ticket_events (
        business_id, ticket_id, actor_user_id, previous_status, new_status, event_type
    ) VALUES (
        v_ticket.business_id, p_ticket_id, v_user_id, 'called', 'serving', 'started_serving'
    );

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 14. complete_ticket
CREATE OR REPLACE FUNCTION public.complete_ticket(
    p_ticket_id UUID,
    p_notes TEXT DEFAULT NULL
)
RETURNS BOOLEAN AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_ticket RECORD;
    v_duration_min INT;
BEGIN
    SELECT * INTO v_ticket FROM public.queue_tickets WHERE id = p_ticket_id FOR UPDATE;

    IF v_ticket IS NULL THEN
        RAISE EXCEPTION 'Ticket not found.';
    END IF;

    IF NOT public.is_business_member(v_ticket.business_id, v_user_id, 'staff') THEN
        RAISE EXCEPTION 'Unauthorized.';
    END IF;

    IF v_ticket.status NOT IN ('serving', 'called') THEN
        RAISE EXCEPTION 'Cannot complete ticket with status %.', v_ticket.status;
    END IF;

    UPDATE public.queue_tickets
    SET status = 'completed',
        completed_at = NOW(),
        updated_at = NOW()
    WHERE id = p_ticket_id;

    -- Dynamically update queue average service time if serving was tracked
    IF v_ticket.serving_started_at IS NOT NULL THEN
        v_duration_min := EXTRACT(EPOCH FROM (NOW() - v_ticket.serving_started_at)) / 60;
        IF v_duration_min > 0 AND v_duration_min < 180 THEN
            UPDATE public.queues
            SET average_service_minutes = ROUND((average_service_minutes * 0.7) + (v_duration_min * 0.3)),
                updated_at = NOW()
            WHERE id = v_ticket.queue_id;
        END IF;
    END IF;

    INSERT INTO public.ticket_events (
        business_id, ticket_id, actor_user_id, previous_status, new_status, event_type, notes
    ) VALUES (
        v_ticket.business_id, p_ticket_id, v_user_id, v_ticket.status, 'completed', 'completed', p_notes
    );

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 15. skip_ticket
CREATE OR REPLACE FUNCTION public.skip_ticket(
    p_ticket_id UUID,
    p_reason TEXT DEFAULT NULL
)
RETURNS BOOLEAN AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_ticket RECORD;
BEGIN
    SELECT * INTO v_ticket FROM public.queue_tickets WHERE id = p_ticket_id FOR UPDATE;

    IF v_ticket IS NULL THEN
        RAISE EXCEPTION 'Ticket not found.';
    END IF;

    IF NOT public.is_business_member(v_ticket.business_id, v_user_id, 'staff') THEN
        RAISE EXCEPTION 'Unauthorized.';
    END IF;

    UPDATE public.queue_tickets
    SET status = 'skipped',
        updated_at = NOW()
    WHERE id = p_ticket_id;

    INSERT INTO public.ticket_events (
        business_id, ticket_id, actor_user_id, previous_status, new_status, event_type, notes
    ) VALUES (
        v_ticket.business_id, p_ticket_id, v_user_id, v_ticket.status, 'skipped', 'skipped', p_reason
    );

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 16. mark_no_show
CREATE OR REPLACE FUNCTION public.mark_no_show(
    p_ticket_id UUID,
    p_reason TEXT DEFAULT NULL
)
RETURNS BOOLEAN AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_ticket RECORD;
BEGIN
    SELECT * INTO v_ticket FROM public.queue_tickets WHERE id = p_ticket_id FOR UPDATE;

    IF v_ticket IS NULL THEN
        RAISE EXCEPTION 'Ticket not found.';
    END IF;

    IF NOT public.is_business_member(v_ticket.business_id, v_user_id, 'staff') THEN
        RAISE EXCEPTION 'Unauthorized.';
    END IF;

    UPDATE public.queue_tickets
    SET status = 'no_show',
        updated_at = NOW()
    WHERE id = p_ticket_id;

    INSERT INTO public.ticket_events (
        business_id, ticket_id, actor_user_id, previous_status, new_status, event_type, notes
    ) VALUES (
        v_ticket.business_id, p_ticket_id, v_user_id, v_ticket.status, 'no_show', 'no_show', p_reason
    );

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 17. cancel_ticket
CREATE OR REPLACE FUNCTION public.cancel_ticket(
    p_ticket_id UUID,
    p_reason TEXT DEFAULT NULL
)
RETURNS BOOLEAN AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_ticket RECORD;
BEGIN
    SELECT * INTO v_ticket FROM public.queue_tickets WHERE id = p_ticket_id FOR UPDATE;

    IF v_ticket IS NULL THEN
        RAISE EXCEPTION 'Ticket not found.';
    END IF;

    -- Allowed for the customer owning the ticket OR hospital staff
    IF v_ticket.customer_id != v_user_id AND NOT public.is_business_member(v_ticket.business_id, v_user_id, 'staff') THEN
        RAISE EXCEPTION 'Unauthorized to cancel this ticket.';
    END IF;

    IF v_ticket.status NOT IN ('waiting', 'called') THEN
        RAISE EXCEPTION 'Cannot cancel ticket with status % (already serving or finalized).', v_ticket.status;
    END IF;

    UPDATE public.queue_tickets
    SET status = 'cancelled',
        cancelled_at = NOW(),
        updated_at = NOW()
    WHERE id = p_ticket_id;

    INSERT INTO public.ticket_events (
        business_id, ticket_id, actor_user_id, previous_status, new_status, event_type, notes
    ) VALUES (
        v_ticket.business_id, p_ticket_id, v_user_id, v_ticket.status, 'cancelled', 'cancelled', p_reason
    );

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 18. pause_queue
CREATE OR REPLACE FUNCTION public.pause_queue(p_queue_id UUID)
RETURNS BOOLEAN AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_queue RECORD;
BEGIN
    SELECT * INTO v_queue FROM public.queues WHERE id = p_queue_id;
    IF v_queue IS NULL THEN
        RAISE EXCEPTION 'Queue not found.';
    END IF;

    IF NOT public.is_business_member(v_queue.business_id, v_user_id, 'manager') THEN
        RAISE EXCEPTION 'Only managers can pause queues.';
    END IF;

    UPDATE public.queues SET status = 'paused', updated_at = NOW() WHERE id = p_queue_id;
    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 19. resume_queue
CREATE OR REPLACE FUNCTION public.resume_queue(p_queue_id UUID)
RETURNS BOOLEAN AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_queue RECORD;
BEGIN
    SELECT * INTO v_queue FROM public.queues WHERE id = p_queue_id;
    IF v_queue IS NULL THEN
        RAISE EXCEPTION 'Queue not found.';
    END IF;

    IF NOT public.is_business_member(v_queue.business_id, v_user_id, 'manager') THEN
        RAISE EXCEPTION 'Only managers can resume queues.';
    END IF;

    UPDATE public.queues SET status = 'active', updated_at = NOW() WHERE id = p_queue_id;
    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 20. get_queue_statistics
CREATE OR REPLACE FUNCTION public.get_queue_statistics(
    p_business_id UUID,
    p_start_date TIMESTAMPTZ DEFAULT (CURRENT_DATE::TIMESTAMPTZ),
    p_end_date TIMESTAMPTZ DEFAULT (NOW())
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_total_today INT;
    v_waiting INT;
    v_serving INT;
    v_completed INT;
    v_cancelled INT;
    v_avg_wait_min NUMERIC;
    v_avg_serve_min NUMERIC;
BEGIN
    IF NOT public.is_business_member(p_business_id, v_user_id, 'staff') AND NOT public.is_platform_admin(v_user_id) THEN
        RAISE EXCEPTION 'Unauthorized to view business queue statistics.';
    END IF;

    SELECT
        COUNT(*),
        COUNT(*) FILTER (WHERE status = 'waiting'),
        COUNT(*) FILTER (WHERE status = 'serving'),
        COUNT(*) FILTER (WHERE status = 'completed'),
        COUNT(*) FILTER (WHERE status = 'cancelled'),
        COALESCE(ROUND(AVG(EXTRACT(EPOCH FROM (called_at - joined_at)) / 60) FILTER (WHERE called_at IS NOT NULL), 1), 0),
        COALESCE(ROUND(AVG(EXTRACT(EPOCH FROM (completed_at - serving_started_at)) / 60) FILTER (WHERE completed_at IS NOT NULL), 1), 0)
    INTO
        v_total_today, v_waiting, v_serving, v_completed, v_cancelled, v_avg_wait_min, v_avg_serve_min
    FROM public.queue_tickets
    WHERE business_id = p_business_id
      AND created_at >= p_start_date
      AND created_at <= p_end_date;

    RETURN jsonb_build_object(
        'total_tickets_today', v_total_today,
        'waiting_customers', v_waiting,
        'currently_serving', v_serving,
        'completed_tickets', v_completed,
        'cancelled_tickets', v_cancelled,
        'average_wait_minutes', v_avg_wait_min,
        'average_service_minutes', v_avg_serve_min
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;
