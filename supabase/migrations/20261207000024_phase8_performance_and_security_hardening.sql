-- Migration 024: Phase 8 Performance Indexes & Privileged RPC Grant Hardening

-- 1. Composite Performance Indexes for Hot Queue & Audit Queries
CREATE INDEX IF NOT EXISTS idx_queue_tickets_biz_status_pos
    ON public.queue_tickets(business_id, status, queue_position_number);

CREATE INDEX IF NOT EXISTS idx_queue_tickets_customer_created
    ON public.queue_tickets(customer_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_audit_logs_biz_created
    ON public.audit_logs(business_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_queues_biz_service_status
    ON public.queues(business_id, service_id, status);

-- 2. Harden Execution Grants on Internal & Privileged SECURITY DEFINER Functions
-- Revoke anon/public execution from privileged admin and internal notification functions
REVOKE ALL ON FUNCTION public.create_queue_notification(UUID, UUID, UUID, public.notification_type, TEXT, TEXT, JSONB, TEXT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.create_queue_notification(UUID, UUID, UUID, public.notification_type, TEXT, TEXT, JSONB, TEXT) FROM anon;
GRANT EXECUTE ON FUNCTION public.create_queue_notification(UUID, UUID, UUID, public.notification_type, TEXT, TEXT, JSONB, TEXT) TO service_role;

REVOKE ALL ON FUNCTION public.review_hospital_verification(UUID, public.verification_status, TEXT, JSONB) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.review_hospital_verification(UUID, public.verification_status, TEXT, JSONB) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.admin_toggle_user_suspension(UUID, BOOLEAN, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_toggle_user_suspension(UUID, BOOLEAN, TEXT) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.admin_manage_platform_admin(UUID, BOOLEAN) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_manage_platform_admin(UUID, BOOLEAN) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.update_platform_settings(JSONB) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_platform_settings(JSONB) TO authenticated, service_role;
