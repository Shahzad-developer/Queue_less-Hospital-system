-- Migration 002: Enums and Custom Types

DO $$ BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'business_type') THEN
        CREATE TYPE public.business_type AS ENUM (
            'hospital',
            'clinic',
            'salon',
            'bank',
            'service_office'
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'business_role') THEN
        CREATE TYPE public.business_role AS ENUM (
            'owner',
            'manager',
            'staff'
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'verification_status') THEN
        CREATE TYPE public.verification_status AS ENUM (
            'pending',
            'verified',
            'rejected',
            'suspended'
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'counter_status') THEN
        CREATE TYPE public.counter_status AS ENUM (
            'active',
            'inactive',
            'paused'
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'queue_status') THEN
        CREATE TYPE public.queue_status AS ENUM (
            'active',
            'paused',
            'closed'
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'ticket_status') THEN
        CREATE TYPE public.ticket_status AS ENUM (
            'waiting',
            'called',
            'serving',
            'completed',
            'cancelled',
            'skipped',
            'no_show'
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'notification_type') THEN
        CREATE TYPE public.notification_type AS ENUM (
            'ticket_created',
            'turn_approaching',
            'ticket_called',
            'ticket_cancelled',
            'queue_delayed'
        );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'delivery_status') THEN
        CREATE TYPE public.delivery_status AS ENUM (
            'pending',
            'sent',
            'failed',
            'delivered'
        );
    END IF;
END $$;
