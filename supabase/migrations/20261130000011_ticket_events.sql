-- Migration 011: Ticket Events (Audit Trail of State Transitions)

CREATE TABLE IF NOT EXISTS public.ticket_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID NOT NULL REFERENCES public.businesses(id) ON DELETE RESTRICT,
    ticket_id UUID NOT NULL REFERENCES public.queue_tickets(id) ON DELETE CASCADE,
    actor_user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    previous_status public.ticket_status,
    new_status public.ticket_status NOT NULL,
    event_type TEXT NOT NULL, -- 'joined', 'called', 'started_serving', 'completed', 'cancelled', 'skipped', 'no_show'
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
