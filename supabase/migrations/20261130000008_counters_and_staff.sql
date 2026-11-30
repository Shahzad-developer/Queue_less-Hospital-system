-- Migration 008: Counters and Counter Staff Assignments

CREATE TABLE IF NOT EXISTS public.counters (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
    department_id UUID REFERENCES public.departments(id) ON DELETE SET NULL,
    name TEXT NOT NULL,
    counter_number TEXT NOT NULL,
    status public.counter_status NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_business_counter_number UNIQUE (business_id, counter_number)
);

CREATE TRIGGER trg_counters_updated_at
    BEFORE UPDATE ON public.counters
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- Counter Staff Assignments
CREATE TABLE IF NOT EXISTS public.counter_staff (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
    counter_id UUID NOT NULL REFERENCES public.counters(id) ON DELETE CASCADE,
    staff_user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_counter_staff UNIQUE (counter_id, staff_user_id)
);
