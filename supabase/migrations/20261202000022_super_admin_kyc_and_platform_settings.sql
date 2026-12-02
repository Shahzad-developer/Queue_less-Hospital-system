-- Migration 022: Super Admin KYC Verification System, Private Document Storage, Platform Settings & Admin RPCs

-- 1. Extend verification_status ENUM with 'under_review'
ALTER TYPE public.verification_status ADD VALUE IF NOT EXISTS 'under_review';

-- 2. Add account suspension tracking to user_profiles (if not present)
ALTER TABLE public.user_profiles
    ADD COLUMN IF NOT EXISTS is_suspended BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS suspended_reason TEXT,
    ADD COLUMN IF NOT EXISTS suspended_at TIMESTAMPTZ;

-- 3. Hospital Verification Requests table
CREATE TABLE IF NOT EXISTS public.hospital_verification_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
    submitted_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    status public.verification_status NOT NULL DEFAULT 'pending',
    checklist JSONB NOT NULL DEFAULT '{
        "registration_certificate": false,
        "operating_license": false,
        "official_address": false,
        "authorized_representative": false,
        "official_contact": false,
        "supporting_documents": false
    }'::jsonb,
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    reviewed_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    reviewed_at TIMESTAMPTZ,
    review_notes TEXT,
    rejection_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Verification Documents table (Metadata + version tracking for private storage)
CREATE TABLE IF NOT EXISTS public.verification_documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
    verification_request_id UUID REFERENCES public.hospital_verification_requests(id) ON DELETE CASCADE,
    uploaded_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    document_type TEXT NOT NULL CHECK (document_type IN (
        'registration_certificate',
        'operating_license',
        'address_proof',
        'representative_id',
        'supporting_document'
    )),
    storage_bucket TEXT NOT NULL DEFAULT 'hospital-verification-docs',
    storage_path TEXT NOT NULL,
    file_name TEXT NOT NULL,
    mime_type TEXT NOT NULL CHECK (mime_type IN ('application/pdf', 'image/jpeg', 'image/png')),
    file_size_bytes BIGINT NOT NULL CHECK (file_size_bytes > 0 AND file_size_bytes <= 10485760), -- Max 10MB
    version INT NOT NULL DEFAULT 1,
    review_status TEXT NOT NULL DEFAULT 'pending' CHECK (review_status IN ('pending', 'approved', 'rejected', 'needs_update')),
    review_notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Verification Reviews History table (Immutable decision log)
CREATE TABLE IF NOT EXISTS public.verification_reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    verification_request_id UUID REFERENCES public.hospital_verification_requests(id) ON DELETE CASCADE,
    business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
    reviewer_user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
    previous_status public.verification_status NOT NULL,
    new_status public.verification_status NOT NULL,
    notes TEXT,
    checklist_snapshot JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Platform Settings table (Single-row platform-wide configuration)
CREATE TABLE IF NOT EXISTS public.platform_settings (
    id INT PRIMARY KEY DEFAULT 1 CHECK (id = 1),
    maintenance_mode BOOLEAN NOT NULL DEFAULT FALSE,
    allow_customer_registration BOOLEAN NOT NULL DEFAULT TRUE,
    allow_hospital_registration BOOLEAN NOT NULL DEFAULT TRUE,
    supported_business_categories TEXT[] NOT NULL DEFAULT ARRAY['hospital'],
    supported_countries TEXT[] NOT NULL DEFAULT ARRAY['US', 'UK', 'CA', 'PK', 'AE', 'IN'],
    verification_requirements JSONB NOT NULL DEFAULT '{
        "require_registration_certificate": true,
        "require_operating_license": true,
        "require_official_address": true,
        "require_authorized_representative": true,
        "require_official_contact": true
    }'::jsonb,
    notification_defaults JSONB NOT NULL DEFAULT '{
        "enable_push": true,
        "enable_email": false,
        "enable_sms": false
    }'::jsonb,
    platform_contact_email TEXT NOT NULL DEFAULT 'support@queueless.health',
    platform_contact_phone TEXT,
    updated_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO public.platform_settings (id) VALUES (1) ON CONFLICT (id) DO NOTHING;

-- 7. Indexes
CREATE INDEX IF NOT EXISTS idx_verif_requests_business ON public.hospital_verification_requests(business_id);
CREATE INDEX IF NOT EXISTS idx_verif_requests_status ON public.hospital_verification_requests(status);
CREATE INDEX IF NOT EXISTS idx_verif_docs_business ON public.verification_documents(business_id);
CREATE INDEX IF NOT EXISTS idx_verif_reviews_business ON public.verification_reviews(business_id);

-- 8. Enable Row Level Security
ALTER TABLE public.hospital_verification_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.verification_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.verification_reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.platform_settings ENABLE ROW LEVEL SECURITY;

-- 9. RLS Policies
-- Verification Requests: Platform admins see all; hospital owner/manager sees own
CREATE POLICY verif_requests_select ON public.hospital_verification_requests
    FOR SELECT USING (
        public.is_platform_admin(auth.uid()) OR
        public.is_business_member(business_id, auth.uid(), 'manager')
    );

CREATE POLICY verif_requests_insert ON public.hospital_verification_requests
    FOR INSERT WITH CHECK (
        public.is_business_member(business_id, auth.uid(), 'owner')
    );

-- Verification Documents: Strictly private to own hospital manager/owner or platform admin
CREATE POLICY verif_docs_select ON public.verification_documents
    FOR SELECT USING (
        public.is_platform_admin(auth.uid()) OR
        public.is_business_member(business_id, auth.uid(), 'manager')
    );

CREATE POLICY verif_docs_insert ON public.verification_documents
    FOR INSERT WITH CHECK (
        public.is_business_member(business_id, auth.uid(), 'manager')
    );

-- Verification Reviews: Platform admins & owning hospital managers can view
CREATE POLICY verif_reviews_select ON public.verification_reviews
    FOR SELECT USING (
        public.is_platform_admin(auth.uid()) OR
        public.is_business_member(business_id, auth.uid(), 'manager')
    );

-- Platform Settings: Everyone authenticated can read non-sensitive flags, only platform admins can update
CREATE POLICY platform_settings_select ON public.platform_settings
    FOR SELECT USING (TRUE);

CREATE POLICY platform_settings_update ON public.platform_settings
    FOR UPDATE USING (public.is_platform_admin(auth.uid()));

-- 10. Private Storage Bucket for Hospital Verification Documents
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'hospital-verification-docs',
    'hospital-verification-docs',
    FALSE, -- NEVER public
    10485760, -- 10MB
    ARRAY['application/pdf', 'image/jpeg', 'image/png']
)
ON CONFLICT (id) DO NOTHING;

-- Storage Object RLS (Drop & recreate cleanly)
DROP POLICY IF EXISTS "Hospital managers upload own verification docs" ON storage.objects;
CREATE POLICY "Hospital managers upload own verification docs"
ON storage.objects FOR INSERT
WITH CHECK (
    bucket_id = 'hospital-verification-docs' AND
    (
        public.is_platform_admin(auth.uid()) OR
        public.is_business_member((storage.foldername(name))[1]::uuid, auth.uid(), 'manager')
    )
);

DROP POLICY IF EXISTS "Authorized admins and hospital managers read verification docs" ON storage.objects;
CREATE POLICY "Authorized admins and hospital managers read verification docs"
ON storage.objects FOR SELECT
USING (
    bucket_id = 'hospital-verification-docs' AND
    (
        public.is_platform_admin(auth.uid()) OR
        public.is_business_member((storage.foldername(name))[1]::uuid, auth.uid(), 'manager')
    )
);

-- 11. RPC: Get Platform Overview Statistics (Super Admin Only)
CREATE OR REPLACE FUNCTION public.get_platform_overview_stats(
    p_start_date TIMESTAMPTZ DEFAULT (NOW() - INTERVAL '30 days'),
    p_end_date TIMESTAMPTZ DEFAULT NOW()
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_result JSONB;
BEGIN
    IF NOT public.is_platform_admin(v_user_id) THEN
        RAISE EXCEPTION 'Unauthorized: Platform Administrator access required.';
    END IF;

    SELECT jsonb_build_object(
        'total_hospitals', (SELECT COUNT(*) FROM public.businesses),
        'verified_hospitals', (SELECT COUNT(*) FROM public.businesses WHERE verification_status = 'verified'),
        'pending_verifications', (SELECT COUNT(*) FROM public.businesses WHERE verification_status IN ('pending', 'under_review')),
        'rejected_hospitals', (SELECT COUNT(*) FROM public.businesses WHERE verification_status = 'rejected'),
        'suspended_hospitals', (SELECT COUNT(*) FROM public.businesses WHERE verification_status = 'suspended'),
        'active_businesses', (SELECT COUNT(*) FROM public.businesses WHERE is_active = TRUE AND verification_status = 'verified'),
        'total_customers', (SELECT COUNT(*) FROM public.user_profiles),
        'total_hospital_owners', (SELECT COUNT(DISTINCT user_id) FROM public.business_members WHERE role = 'owner' AND status = 'active'),
        'total_hospital_staff', (SELECT COUNT(DISTINCT user_id) FROM public.business_members WHERE status = 'active'),
        'total_tickets', (SELECT COUNT(*) FROM public.queue_tickets WHERE created_at BETWEEN p_start_date AND p_end_date),
        'tickets_today', (SELECT COUNT(*) FROM public.queue_tickets WHERE created_at >= CURRENT_DATE::TIMESTAMPTZ),
        'active_queues', (SELECT COUNT(*) FROM public.queues WHERE status = 'active'),
        'completed_tickets', (SELECT COUNT(*) FROM public.queue_tickets WHERE status = 'completed' AND created_at BETWEEN p_start_date AND p_end_date)
    ) INTO v_result;

    RETURN v_result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 12. RPC: Review Hospital Verification (Transactional KYC Decision)
CREATE OR REPLACE FUNCTION public.review_hospital_verification(
    p_business_id UUID,
    p_new_status public.verification_status,
    p_notes TEXT DEFAULT NULL,
    p_checklist JSONB DEFAULT NULL
)
RETURNS JSONB AS $$
DECLARE
    v_admin_id UUID := auth.uid();
    v_biz RECORD;
    v_req_id UUID;
    v_owner_id UUID;
BEGIN
    IF NOT public.is_platform_admin(v_admin_id) THEN
        RAISE EXCEPTION 'Unauthorized: Only active platform administrators can verify or suspend hospitals.';
    END IF;

    SELECT * INTO v_biz FROM public.businesses WHERE id = p_business_id FOR UPDATE;
    IF v_biz IS NULL THEN
        RAISE EXCEPTION 'Hospital business record not found.';
    END IF;

    -- Prevent invalid transitions
    IF v_biz.verification_status = p_new_status THEN
        RAISE EXCEPTION 'Hospital is already in % status.', p_new_status;
    END IF;

    IF p_new_status = 'rejected' AND (p_notes IS NULL OR trim(p_notes) = '') THEN
        RAISE EXCEPTION 'Rejection reason is required when rejecting a hospital verification.';
    END IF;

    -- Update business status & active flag
    UPDATE public.businesses
    SET verification_status = p_new_status,
        is_active = CASE
            WHEN p_new_status = 'verified' THEN TRUE
            WHEN p_new_status IN ('suspended', 'rejected') THEN FALSE
            ELSE is_active
        END,
        updated_at = NOW()
    WHERE id = p_business_id;

    -- Update or create verification request record
    SELECT id INTO v_req_id
    FROM public.hospital_verification_requests
    WHERE business_id = p_business_id
    ORDER BY created_at DESC
    LIMIT 1;

    IF v_req_id IS NOT NULL THEN
        UPDATE public.hospital_verification_requests
        SET status = p_new_status,
            reviewed_by = v_admin_id,
            reviewed_at = NOW(),
            review_notes = COALESCE(p_notes, review_notes),
            rejection_reason = CASE WHEN p_new_status = 'rejected' THEN p_notes ELSE rejection_reason END,
            checklist = COALESCE(p_checklist, checklist),
            updated_at = NOW()
        WHERE id = v_req_id;
    ELSE
        INSERT INTO public.hospital_verification_requests (
            business_id, status, reviewed_by, reviewed_at, review_notes,
            rejection_reason, checklist
        ) VALUES (
            p_business_id, p_new_status, v_admin_id, NOW(), p_notes,
            CASE WHEN p_new_status = 'rejected' THEN p_notes ELSE NULL END,
            COALESCE(p_checklist, '{}'::jsonb)
        )
        RETURNING id INTO v_req_id;
    END IF;

    -- Immutable verification review log
    INSERT INTO public.verification_reviews (
        verification_request_id, business_id, reviewer_user_id,
        previous_status, new_status, notes, checklist_snapshot
    ) VALUES (
        v_req_id, p_business_id, v_admin_id,
        v_biz.verification_status, p_new_status, p_notes, COALESCE(p_checklist, '{}'::jsonb)
    );

    -- Immutable platform audit log
    INSERT INTO public.audit_logs (
        business_id, actor_user_id, action, entity_type, entity_id, metadata
    ) VALUES (
        p_business_id, v_admin_id,
        'hospital_verification_' || p_new_status::text,
        'business', p_business_id,
        jsonb_build_object(
            'previous_status', v_biz.verification_status,
            'new_status', p_new_status,
            'notes', p_notes
        )
    );

    -- Notify hospital owner
    SELECT user_id INTO v_owner_id
    FROM public.business_members
    WHERE business_id = p_business_id AND role = 'owner' AND status = 'active'
    LIMIT 1;

    IF v_owner_id IS NOT NULL THEN
        PERFORM public.create_queue_notification(
            v_owner_id,
            p_business_id,
            NULL,
            'announcement'::public.notification_type,
            'Hospital Verification Update: ' || initcap(replace(p_new_status::text, '_', ' ')),
            'Your hospital "' || v_biz.name || '" verification status is now ' || p_new_status::text ||
            CASE WHEN p_notes IS NOT NULL THEN '. Note: ' || p_notes ELSE '.' END,
            jsonb_build_object('verification_status', p_new_status, 'business_id', p_business_id),
            'high'
        );
    END IF;

    RETURN jsonb_build_object(
        'success', true,
        'business_id', p_business_id,
        'previous_status', v_biz.verification_status,
        'new_status', p_new_status
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 13. RPC: Admin Toggle User Suspension (Preserves historical records)
CREATE OR REPLACE FUNCTION public.admin_toggle_user_suspension(
    p_target_user_id UUID,
    p_suspend BOOLEAN,
    p_reason TEXT DEFAULT NULL
)
RETURNS BOOLEAN AS $$
DECLARE
    v_admin_id UUID := auth.uid();
BEGIN
    IF NOT public.is_platform_admin(v_admin_id) THEN
        RAISE EXCEPTION 'Unauthorized: Platform Administrator access required.';
    END IF;

    IF p_target_user_id = v_admin_id AND p_suspend = TRUE THEN
        RAISE EXCEPTION 'Administrators cannot suspend their own account.';
    END IF;

    UPDATE public.user_profiles
    SET is_suspended = p_suspend,
        suspended_reason = CASE WHEN p_suspend THEN p_reason ELSE NULL END,
        suspended_at = CASE WHEN p_suspend THEN NOW() ELSE NULL END,
        updated_at = NOW()
    WHERE user_id = p_target_user_id;

    INSERT INTO public.audit_logs (
        actor_user_id, action, entity_type, entity_id, metadata
    ) VALUES (
        v_admin_id,
        CASE WHEN p_suspend THEN 'user_suspended' ELSE 'user_restored' END,
        'user_profile', p_target_user_id,
        jsonb_build_object('reason', p_reason)
    );

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 14. RPC: Admin Provision / Revoke Platform Admin (Last-admin protection)
CREATE OR REPLACE FUNCTION public.admin_manage_platform_admin(
    p_target_user_id UUID,
    p_grant BOOLEAN
)
RETURNS BOOLEAN AS $$
DECLARE
    v_admin_id UUID := auth.uid();
    v_active_admin_count INT;
BEGIN
    IF NOT public.is_platform_admin(v_admin_id) THEN
        RAISE EXCEPTION 'Unauthorized: Platform Administrator access required.';
    END IF;

    IF p_grant = FALSE THEN
        IF p_target_user_id = v_admin_id THEN
            RAISE EXCEPTION 'Self-revocation of platform administrator privileges is blocked.';
        END IF;

        SELECT COUNT(*) INTO v_active_admin_count
        FROM public.platform_admins
        WHERE is_active = TRUE;

        IF v_active_admin_count <= 1 THEN
            RAISE EXCEPTION 'Cannot revoke the last active platform administrator.';
        END IF;

        UPDATE public.platform_admins
        SET is_active = FALSE
        WHERE user_id = p_target_user_id;
    ELSE
        INSERT INTO public.platform_admins (user_id, is_active, granted_by)
        VALUES (p_target_user_id, TRUE, v_admin_id)
        ON CONFLICT (user_id) DO UPDATE
            SET is_active = TRUE,
                granted_by = v_admin_id;
    END IF;

    INSERT INTO public.audit_logs (
        actor_user_id, action, entity_type, entity_id, metadata
    ) VALUES (
        v_admin_id,
        CASE WHEN p_grant THEN 'platform_admin_granted' ELSE 'platform_admin_revoked' END,
        'platform_admin', p_target_user_id,
        jsonb_build_object('target_user_id', p_target_user_id, 'granted', p_grant)
    );

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;

-- 15. RPC: Update Platform Settings (Server-side admin check + audit)
CREATE OR REPLACE FUNCTION public.update_platform_settings(p_settings JSONB)
RETURNS JSONB AS $$
DECLARE
    v_admin_id UUID := auth.uid();
    v_updated RECORD;
BEGIN
    IF NOT public.is_platform_admin(v_admin_id) THEN
        RAISE EXCEPTION 'Unauthorized: Only platform administrators can update global settings.';
    END IF;

    UPDATE public.platform_settings
    SET maintenance_mode = COALESCE((p_settings->>'maintenance_mode')::boolean, maintenance_mode),
        allow_customer_registration = COALESCE((p_settings->>'allow_customer_registration')::boolean, allow_customer_registration),
        allow_hospital_registration = COALESCE((p_settings->>'allow_hospital_registration')::boolean, allow_hospital_registration),
        platform_contact_email = COALESCE(p_settings->>'platform_contact_email', platform_contact_email),
        platform_contact_phone = COALESCE(p_settings->>'platform_contact_phone', platform_contact_phone),
        verification_requirements = COALESCE(p_settings->'verification_requirements', verification_requirements),
        notification_defaults = COALESCE(p_settings->'notification_defaults', notification_defaults),
        updated_by = v_admin_id,
        updated_at = NOW()
    WHERE id = 1
    RETURNING * INTO v_updated;

    INSERT INTO public.audit_logs (
        actor_user_id, action, entity_type, entity_id, metadata
    ) VALUES (
        v_admin_id, 'platform_settings_updated', 'platform_settings', NULL, p_settings
    );

    RETURN to_jsonb(v_updated);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;
