# Database Specification - QueueLess Multi-Tenant Schema

## 1. Overview
The QueueLess database is built on Supabase PostgreSQL with UUID primary keys, multi-tenant isolation keyed by `business_id`, granular Row Level Security (RLS) on all tables, and transaction-safe PostgreSQL RPC functions for state mutations.

## 2. Relational Schema & Tables

### 2.1 Identity & Organization
- **`user_profiles`**: Extends `auth.users` with `full_name`, `email`, `phone`, `avatar_url`, and timestamps.
- **`businesses`**: Independent tenant organizations (hospitals, clinics, etc.) containing `name`, `slug`, `business_type`, `address`, `city`, `country`, `latitude`, `longitude`, `phone`, `email`, `website`, `logo_url`, `timezone`, `verification_status` (`pending`, `verified`, `rejected`, `suspended`), and `is_active`.
- **`business_members`**: RBAC mapping linking users to businesses with role (`owner`, `manager`, `staff`) and status (`active`, `suspended`). Enforces unique `(business_id, user_id)`.
- **`business_invitations`**: Secure token-hashed invitations (`invitation_token_hash`) with 7-day expiration and audit tracking.
- **`platform_admins`**: Super-administrator table protected against self-assignment.

### 2.2 Hospital Structural Entities
- **`departments`**: Medical divisions (`Emergency`, `Pediatrics`, `Cardiology`) scoped to `business_id`.
- **`services`**: Consultation/triage offerings with `estimated_service_minutes`.
- **`business_hours`**: Operating hours per day of the week (0-6) with opening/closing times and `is_closed` boolean.
- **`counters`**: Physical consultation desks / registration windows with `counter_number` and status (`active`, `inactive`, `paused`).
- **`counter_staff`**: Assignment of staff members to physical counters.

### 2.3 Queue & Concurrency Operations
- **`queues`**: Daily active queues scoped to `(service_id, queue_date)`. Contains `prefix`, `current_ticket_number`, `daily_counter`, `average_service_minutes`, and status (`active`, `paused`, `closed`).
- **`queue_tickets`**: Atomic tickets generated via `join_queue`.
  - Statuses: `waiting`, `called`, `serving`, `completed`, `cancelled`, `skipped`, `no_show`.
  - Constraint: `uq_active_ticket_per_customer_queue` prevents customers from holding multiple active tickets (`waiting`, `called`, `serving`) in the same queue.
  - Constraint: `uq_ticket_idempotency` ensures idempotent join retries.
- **`ticket_events`**: Immutable event trail recording every state transition (`joined`, `called`, `started_serving`, `completed`, `cancelled`, `skipped`, `no_show`) with actor references.

### 2.4 Customer Engagement & Audit
- **`favorite_hospitals`**: Unique patient favorites `(user_id, business_id)`.
- **`reviews`**: Ratings (1-5) and feedback conditioned strictly on completed tickets (`status = 'completed'`).
- **`device_tokens`**: Active FCM push tokens with platform classification (`android`, `ios`, `web`).
- **`notifications`**: Dispatched alert logs for FCM delivery.
- **`audit_logs`**: Administrative and operational audit records.

## 3. Ordered Migrations Directory (`supabase/migrations/`)
1. `20261130000001_extensions_and_utilities.sql`
2. `20261130000002_enums_and_types.sql`
3. `20261130000003_user_profiles.sql`
4. `20261130000004_businesses_and_memberships.sql`
5. `20261130000005_departments.sql`
6. `20261130000006_services.sql`
7. `20261130000007_business_hours.sql`
8. `20261130000008_counters_and_staff.sql`
9. `20261130000009_queues.sql`
10. `20261130000010_queue_tickets.sql`
11. `20261130000011_ticket_events.sql`
12. `20261130000012_favorite_hospitals.sql`
13. `20261130000013_reviews.sql`
14. `20261130000014_device_tokens.sql`
15. `20261130000015_notifications.sql`
16. `20261130000016_platform_admins_and_audit_logs.sql`
17. `20261130000017_indexes_and_constraints.sql`
18. `20261130000018_rls_policies.sql`
19. `20261130000019_rpc_functions.sql`
20. `20261130000020_realtime_publication.sql`
