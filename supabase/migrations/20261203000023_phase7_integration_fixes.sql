-- Migration 023: Phase 7 Integration Fixes (user_profiles.id alignment & real hospital analytics RPC)

-- 1. Fix admin_toggle_user_suspension to reference user_profiles.id (which references auth.users.id)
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
    WHERE id = p_target_user_id;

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

-- 2. RPC: get_hospital_analytics_breakdown (Real database analytics for Business Dashboard)
CREATE OR REPLACE FUNCTION public.get_hospital_analytics_breakdown(
    p_business_id UUID,
    p_days INT DEFAULT 7
)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_daily JSONB;
    v_by_department JSONB;
BEGIN
    IF NOT public.is_business_member(p_business_id, v_user_id, 'manager') AND NOT public.is_platform_admin(v_user_id) THEN
        RAISE EXCEPTION 'Unauthorized: Manager or Owner access required for hospital analytics.';
    END IF;

    SELECT COALESCE(jsonb_agg(row_to_json(d)), '[]'::jsonb) INTO v_daily
    FROM (
        SELECT
            to_char(date_trunc('day', created_at), 'Dy') AS day,
            COUNT(*) AS total,
            COUNT(*) FILTER (WHERE status = 'completed') AS completed,
            COUNT(*) FILTER (WHERE status IN ('cancelled', 'no_show')) AS cancelled
        FROM public.queue_tickets
        WHERE business_id = p_business_id
          AND created_at >= (NOW() - (p_days || ' days')::interval)
        GROUP BY date_trunc('day', created_at)
        ORDER BY date_trunc('day', created_at) ASC
    ) d;

    SELECT COALESCE(jsonb_agg(row_to_json(dept)), '[]'::jsonb) INTO v_by_department
    FROM (
        SELECT
            COALESCE(dp.name, 'General') AS name,
            COUNT(qt.id) AS value
        FROM public.queue_tickets qt
        LEFT JOIN public.queues q ON q.id = qt.queue_id
        LEFT JOIN public.departments dp ON dp.id = q.department_id
        WHERE qt.business_id = p_business_id
          AND qt.created_at >= (NOW() - (p_days || ' days')::interval)
        GROUP BY dp.name
        ORDER BY value DESC
    ) dept;

    RETURN jsonb_build_object(
        'daily_volume', v_daily,
        'department_breakdown', v_by_department
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, pg_temp;
