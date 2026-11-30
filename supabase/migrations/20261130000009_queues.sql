-- Migration 009: Queue Definitions

CREATE TABLE IF NOT EXISTS public.queues (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE CASCADE,
    department_id UUID NOT NULL REFERENCES public.departments(id) ON DELETE CASCADE,
    service_id UUID NOT NULL REFERENCES public.services(id) ON DELETE CASCADE,
    counter_id UUID REFERENCES public.counters(id) ON DELETE SET NULL,
    queue_date DATE NOT NULL DEFAULT CURRENT_DATE,
    queue_name TEXT NOT NULL,
    prefix TEXT NOT NULL DEFAULT 'A',
    current_ticket_number INT NOT NULL DEFAULT 0,
    daily_counter INT NOT NULL DEFAULT 0,
    average_service_minutes INT NOT NULL DEFAULT 15,
    status public.queue_status NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_service_queue_date UNIQUE (service_id, queue_date)
);

CREATE TRIGGER trg_queues_updated_at
    BEFORE UPDATE ON public.queues
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();
