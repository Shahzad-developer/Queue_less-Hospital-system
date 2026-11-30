-- Migration 017: Comprehensive Performance Indexes and Integrity Constraints

-- Businesses Indexes
CREATE INDEX IF NOT EXISTS idx_businesses_active_verified 
    ON public.businesses (is_active, verification_status);
CREATE INDEX IF NOT EXISTS idx_businesses_type 
    ON public.businesses (business_type);
CREATE INDEX IF NOT EXISTS idx_businesses_lat_lon 
    ON public.businesses (latitude, longitude);
CREATE INDEX IF NOT EXISTS idx_businesses_slug 
    ON public.businesses (slug);

-- Business Members
CREATE INDEX IF NOT EXISTS idx_business_members_user 
    ON public.business_members (user_id);
CREATE INDEX IF NOT EXISTS idx_business_members_business_role 
    ON public.business_members (business_id, role, status);

-- Departments & Services
CREATE INDEX IF NOT EXISTS idx_departments_business_active 
    ON public.departments (business_id, is_active);
CREATE INDEX IF NOT EXISTS idx_services_dept_active 
    ON public.services (department_id, is_active);
CREATE INDEX IF NOT EXISTS idx_services_business 
    ON public.services (business_id);

-- Counters & Staff
CREATE INDEX IF NOT EXISTS idx_counters_business_status 
    ON public.counters (business_id, status);
CREATE INDEX IF NOT EXISTS idx_counter_staff_counter 
    ON public.counter_staff (counter_id);
CREATE INDEX IF NOT EXISTS idx_counter_staff_user 
    ON public.counter_staff (staff_user_id);

-- Queues
CREATE INDEX IF NOT EXISTS idx_queues_business_date 
    ON public.queues (business_id, queue_date, status);
CREATE INDEX IF NOT EXISTS idx_queues_service_date 
    ON public.queues (service_id, queue_date);

-- Queue Tickets
CREATE INDEX IF NOT EXISTS idx_queue_tickets_queue_status 
    ON public.queue_tickets (queue_id, status, queue_position_number);
CREATE INDEX IF NOT EXISTS idx_queue_tickets_customer 
    ON public.queue_tickets (customer_id, status);
CREATE INDEX IF NOT EXISTS idx_queue_tickets_business_created 
    ON public.queue_tickets (business_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_queue_tickets_counter 
    ON public.queue_tickets (counter_id);

-- Ticket Events
CREATE INDEX IF NOT EXISTS idx_ticket_events_ticket_created 
    ON public.ticket_events (ticket_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_ticket_events_business 
    ON public.ticket_events (business_id, created_at DESC);

-- Customer Favorites & Reviews
CREATE INDEX IF NOT EXISTS idx_favorite_hospitals_user 
    ON public.favorite_hospitals (user_id);
CREATE INDEX IF NOT EXISTS idx_reviews_business 
    ON public.reviews (business_id, rating);
CREATE INDEX IF NOT EXISTS idx_reviews_customer 
    ON public.reviews (customer_id);

-- Device Tokens & Notifications
CREATE INDEX IF NOT EXISTS idx_device_tokens_user_active 
    ON public.device_tokens (user_id, is_active);
CREATE INDEX IF NOT EXISTS idx_notifications_user_delivery 
    ON public.notifications (user_id, delivery_status, created_at DESC);

-- Audit Logs
CREATE INDEX IF NOT EXISTS idx_audit_logs_business_created 
    ON public.audit_logs (business_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_audit_logs_actor 
    ON public.audit_logs (actor_user_id, created_at DESC);
