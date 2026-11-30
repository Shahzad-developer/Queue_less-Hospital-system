-- Migration 018: Strict Multi-Tenant Row Level Security (RLS) Policies

-- 1. Helper Security Functions (SECURITY DEFINER to prevent recursive RLS)
CREATE OR REPLACE FUNCTION public.is_platform_admin(p_user_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    IF p_user_id IS NULL THEN
        RETURN FALSE;
    END IF;
    RETURN EXISTS (
        SELECT 1 FROM public.platform_admins
        WHERE user_id = p_user_id AND is_active = TRUE
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth;

CREATE OR REPLACE FUNCTION public.is_business_member(
    p_business_id UUID,
    p_user_id UUID,
    p_required_role public.business_role DEFAULT NULL
)
RETURNS BOOLEAN AS $$
DECLARE
    v_role public.business_role;
BEGIN
    IF p_user_id IS NULL OR p_business_id IS NULL THEN
        RETURN FALSE;
    END IF;

    -- Platform admins bypass tenant checks for inspection/administration
    IF public.is_platform_admin(p_user_id) THEN
        RETURN TRUE;
    END IF;

    SELECT role INTO v_role
    FROM public.business_members
    WHERE business_id = p_business_id
      AND user_id = p_user_id
      AND status = 'active';

    IF v_role IS NULL THEN
        RETURN FALSE;
    END IF;

    IF p_required_role IS NULL THEN
        RETURN TRUE;
    ELSIF p_required_role = 'staff' THEN
        RETURN v_role IN ('owner', 'manager', 'staff');
    ELSIF p_required_role = 'manager' THEN
        RETURN v_role IN ('owner', 'manager');
    ELSIF p_required_role = 'owner' THEN
        RETURN v_role = 'owner';
    END IF;

    RETURN FALSE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth;

-- 2. Enable RLS on All Tables
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.businesses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.business_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.business_invitations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.departments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.business_hours ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.counters ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.counter_staff ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.queues ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.queue_tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ticket_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.favorite_hospitals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.device_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.platform_admins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

-- 3. USER_PROFILES Policies
DROP POLICY IF EXISTS "Users can read own profile" ON public.user_profiles;
CREATE POLICY "Users can read own profile"
    ON public.user_profiles FOR SELECT
    USING (auth.uid() = id OR public.is_platform_admin(auth.uid()));

DROP POLICY IF EXISTS "Users can update own profile" ON public.user_profiles;
CREATE POLICY "Users can update own profile"
    ON public.user_profiles FOR UPDATE
    USING (auth.uid() = id);

DROP POLICY IF EXISTS "Hospital staff can view patient profile for their queue" ON public.user_profiles;
CREATE POLICY "Hospital staff can view patient profile for their queue"
    ON public.user_profiles FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM public.queue_tickets qt
            JOIN public.business_members bm ON bm.business_id = qt.business_id
            WHERE qt.customer_id = user_profiles.id
              AND bm.user_id = auth.uid()
              AND bm.status = 'active'
        )
    );

-- 4. BUSINESSES Policies
-- Public can read safe public info of verified active businesses
DROP POLICY IF EXISTS "Public can view verified active businesses" ON public.businesses;
CREATE POLICY "Public can view verified active businesses"
    ON public.businesses FOR SELECT
    USING (is_active = TRUE AND verification_status = 'verified');

-- Business members can view their own business
DROP POLICY IF EXISTS "Members can view their business" ON public.businesses;
CREATE POLICY "Members can view their business"
    ON public.businesses FOR SELECT
    USING (public.is_business_member(id, auth.uid()));

-- Owners and Platform Admins can update their business
DROP POLICY IF EXISTS "Owners can update their business" ON public.businesses;
CREATE POLICY "Owners can update their business"
    ON public.businesses FOR UPDATE
    USING (public.is_business_member(id, auth.uid(), 'owner'));

-- 5. BUSINESS_MEMBERS Policies
DROP POLICY IF EXISTS "Members can view other members in same business" ON public.business_members;
CREATE POLICY "Members can view other members in same business"
    ON public.business_members FOR SELECT
    USING (public.is_business_member(business_id, auth.uid()));

-- 6. DEPARTMENTS & SERVICES & BUSINESS_HOURS & COUNTERS Policies
-- Public view of active items for verified businesses
DROP POLICY IF EXISTS "Public view active departments" ON public.departments;
CREATE POLICY "Public view active departments"
    ON public.departments FOR SELECT
    USING (
        is_active = TRUE AND EXISTS (
            SELECT 1 FROM public.businesses b
            WHERE b.id = departments.business_id AND b.is_active = TRUE AND b.verification_status = 'verified'
        )
    );

DROP POLICY IF EXISTS "Members view all departments" ON public.departments;
CREATE POLICY "Members view all departments"
    ON public.departments FOR SELECT
    USING (public.is_business_member(business_id, auth.uid()));

DROP POLICY IF EXISTS "Managers can mutate departments" ON public.departments;
CREATE POLICY "Managers can mutate departments"
    ON public.departments FOR ALL
    USING (public.is_business_member(business_id, auth.uid(), 'manager'));

-- Services
DROP POLICY IF EXISTS "Public view active services" ON public.services;
CREATE POLICY "Public view active services"
    ON public.services FOR SELECT
    USING (
        is_active = TRUE AND EXISTS (
            SELECT 1 FROM public.businesses b
            WHERE b.id = services.business_id AND b.is_active = TRUE AND b.verification_status = 'verified'
        )
    );

DROP POLICY IF EXISTS "Members view all services" ON public.services;
CREATE POLICY "Members view all services"
    ON public.services FOR SELECT
    USING (public.is_business_member(business_id, auth.uid()));

DROP POLICY IF EXISTS "Managers can mutate services" ON public.services;
CREATE POLICY "Managers can mutate services"
    ON public.services FOR ALL
    USING (public.is_business_member(business_id, auth.uid(), 'manager'));

-- Business Hours
DROP POLICY IF EXISTS "Public view business hours" ON public.business_hours;
CREATE POLICY "Public view business hours"
    ON public.business_hours FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM public.businesses b
            WHERE b.id = business_hours.business_id AND b.is_active = TRUE AND b.verification_status = 'verified'
        )
    );

DROP POLICY IF EXISTS "Managers can mutate business hours" ON public.business_hours;
CREATE POLICY "Managers can mutate business hours"
    ON public.business_hours FOR ALL
    USING (public.is_business_member(business_id, auth.uid(), 'manager'));

-- Counters
DROP POLICY IF EXISTS "Staff can view counters" ON public.counters;
CREATE POLICY "Staff can view counters"
    ON public.counters FOR SELECT
    USING (public.is_business_member(business_id, auth.uid()));

DROP POLICY IF EXISTS "Managers can mutate counters" ON public.counters;
CREATE POLICY "Managers can mutate counters"
    ON public.counters FOR ALL
    USING (public.is_business_member(business_id, auth.uid(), 'manager'));

-- Counter Staff
DROP POLICY IF EXISTS "Staff can view counter staff" ON public.counter_staff;
CREATE POLICY "Staff can view counter staff"
    ON public.counter_staff FOR SELECT
    USING (public.is_business_member(business_id, auth.uid()));

DROP POLICY IF EXISTS "Managers can mutate counter staff" ON public.counter_staff;
CREATE POLICY "Managers can mutate counter staff"
    ON public.counter_staff FOR ALL
    USING (public.is_business_member(business_id, auth.uid(), 'manager'));

-- 7. QUEUES Policies
DROP POLICY IF EXISTS "Public can view active queues" ON public.queues;
CREATE POLICY "Public can view active queues"
    ON public.queues FOR SELECT
    USING (
        status = 'active' AND EXISTS (
            SELECT 1 FROM public.businesses b
            WHERE b.id = queues.business_id AND b.is_active = TRUE AND b.verification_status = 'verified'
        )
    );

DROP POLICY IF EXISTS "Staff can view all queues of their business" ON public.queues;
CREATE POLICY "Staff can view all queues of their business"
    ON public.queues FOR SELECT
    USING (public.is_business_member(business_id, auth.uid()));

-- 8. QUEUE_TICKETS Policies
-- Customers can view their own tickets
DROP POLICY IF EXISTS "Customers can view their own tickets" ON public.queue_tickets;
CREATE POLICY "Customers can view their own tickets"
    ON public.queue_tickets FOR SELECT
    USING (auth.uid() = customer_id);

-- Staff can view all tickets in their business
DROP POLICY IF EXISTS "Staff can view tickets in their business" ON public.queue_tickets;
CREATE POLICY "Staff can view tickets in their business"
    ON public.queue_tickets FOR SELECT
    USING (public.is_business_member(business_id, auth.uid()));

-- Note: INSERT, UPDATE, DELETE on queue_tickets are handled strictly via RPC functions (SECURITY DEFINER)
-- Direct client writes are revoked for maximum concurrency safety and fraud prevention!

-- 9. TICKET_EVENTS Policies
DROP POLICY IF EXISTS "Customers view events of their tickets" ON public.ticket_events;
CREATE POLICY "Customers view events of their tickets"
    ON public.ticket_events FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM public.queue_tickets qt
            WHERE qt.id = ticket_events.ticket_id AND qt.customer_id = auth.uid()
        )
    );

DROP POLICY IF EXISTS "Staff view events of their business" ON public.ticket_events;
CREATE POLICY "Staff view events of their business"
    ON public.ticket_events FOR SELECT
    USING (public.is_business_member(business_id, auth.uid()));

-- 10. FAVORITE_HOSPITALS Policies
DROP POLICY IF EXISTS "Users can manage own favorites" ON public.favorite_hospitals;
CREATE POLICY "Users can manage own favorites"
    ON public.favorite_hospitals FOR ALL
    USING (auth.uid() = user_id);

-- 11. REVIEWS Policies
DROP POLICY IF EXISTS "Public can view reviews" ON public.reviews;
CREATE POLICY "Public can view reviews"
    ON public.reviews FOR SELECT
    USING (TRUE);

DROP POLICY IF EXISTS "Customers can create reviews for completed tickets" ON public.reviews;
CREATE POLICY "Customers can create reviews for completed tickets"
    ON public.reviews FOR INSERT
    WITH CHECK (
        auth.uid() = customer_id AND EXISTS (
            SELECT 1 FROM public.queue_tickets qt
            WHERE qt.id = reviews.ticket_id
              AND qt.customer_id = auth.uid()
              AND qt.status = 'completed'
        )
    );

-- 12. DEVICE_TOKENS Policies
DROP POLICY IF EXISTS "Users can manage own device tokens" ON public.device_tokens;
CREATE POLICY "Users can manage own device tokens"
    ON public.device_tokens FOR ALL
    USING (auth.uid() = user_id);

-- 13. NOTIFICATIONS Policies
DROP POLICY IF EXISTS "Users can view own notifications" ON public.notifications;
CREATE POLICY "Users can view own notifications"
    ON public.notifications FOR SELECT
    USING (auth.uid() = user_id);

-- 14. PLATFORM_ADMINS Policies
DROP POLICY IF EXISTS "Only platform admins can view platform admins" ON public.platform_admins;
CREATE POLICY "Only platform admins can view platform admins"
    ON public.platform_admins FOR SELECT
    USING (public.is_platform_admin(auth.uid()));

-- 15. AUDIT_LOGS Policies
DROP POLICY IF EXISTS "Owners can view their business audit logs" ON public.audit_logs;
CREATE POLICY "Owners can view their business audit logs"
    ON public.audit_logs FOR SELECT
    USING (
        business_id IS NOT NULL AND public.is_business_member(business_id, auth.uid(), 'owner')
        OR public.is_platform_admin(auth.uid())
    );
