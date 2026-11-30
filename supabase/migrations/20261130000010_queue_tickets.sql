-- Migration 010: Queue Tickets

CREATE TABLE IF NOT EXISTS public.queue_tickets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE RESTRICT,
    queue_id UUID NOT NULL REFERENCES public.queues(id) ON DELETE RESTRICT,
    customer_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
    ticket_number TEXT NOT NULL,
    queue_position_number INT NOT NULL,
    status public.ticket_status NOT NULL DEFAULT 'waiting',
    estimated_wait_minutes INT NOT NULL DEFAULT 0,
    counter_id UUID REFERENCES public.counters(id) ON DELETE SET NULL,
    served_by_user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    idempotency_key TEXT,
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    called_at TIMESTAMPTZ,
    serving_started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_queue_ticket_number UNIQUE (queue_id, ticket_number)
);

CREATE TRIGGER trg_queue_tickets_updated_at
    BEFORE UPDATE ON public.queue_tickets
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- Partial unique index: A customer can only hold ONE active ticket ('waiting', 'called', 'serving') per queue!
CREATE UNIQUE INDEX IF NOT EXISTS uq_active_ticket_per_customer_queue
    ON public.queue_tickets (queue_id, customer_id)
    WHERE status IN ('waiting', 'called', 'serving');

-- Unique idempotency key per queue (when supplied)
CREATE UNIQUE INDEX IF NOT EXISTS uq_ticket_idempotency
    ON public.queue_tickets (queue_id, idempotency_key)
    WHERE idempotency_key IS NOT NULL;
