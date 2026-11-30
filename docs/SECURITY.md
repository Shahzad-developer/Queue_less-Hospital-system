# Security & Multi-Tenant Isolation Architecture - QueueLess

## 1. Zero-Trust Database Policy
In QueueLess, client applications (Flutter mobile app, React Business Dashboard, React Admin Dashboard) are treated as untrusted callers. No client is granted direct SQL `INSERT`, `UPDATE`, or `DELETE` access to queue tickets or audit logs. All state transitions must occur through audited PostgreSQL RPC functions with `SECURITY DEFINER` and a fixed `search_path = public, auth, pg_temp;`.

## 2. Non-Recursive Security Helper Functions
To prevent infinite recursion during RLS evaluation, helper functions run with elevated definer privileges:
- `public.is_platform_admin(p_user_id UUID) RETURNS BOOLEAN`
- `public.is_business_member(p_business_id UUID, p_user_id UUID, p_required_role business_role DEFAULT NULL) RETURNS BOOLEAN`

## 3. Row Level Security Matrix

| Table | Anonymous / Public | Customer / Patient | Staff Member | Manager | Owner | Platform Admin |
|---|---|---|---|---|---|---|
| `user_profiles` | None | Own Profile | Queue Patients | Queue Patients | Queue Patients | All Profiles |
| `businesses` | Active Verified | Active Verified | Own Business | Own Business | Update Own Business | Full Access |
| `business_members`| None | None | Same Business | Same Business | Manage Members | Full Access |
| `departments` | Verified Active | Verified Active | Same Business | Full CRUD | Full CRUD | Full Access |
| `services` | Verified Active | Verified Active | Same Business | Full CRUD | Full CRUD | Full Access |
| `counters` | None | None | View Own | Full CRUD | Full CRUD | Full Access |
| `queues` | Active Queues | Active Queues | View Own | Full CRUD | Full CRUD | Full Access |
| `queue_tickets` | None | Own Tickets | View Own Business | View Own Business | View Own Business | Full Access |
| `ticket_events` | None | Own Ticket Events| Own Business | Own Business | Own Business | Full Access |
| `favorite_hospitals`| None | Own Favorites | Own Favorites | Own Favorites | Own Favorites | All |
| `reviews` | Public View | Create if Completed | Public View | Public View | Public View | Moderate |
| `device_tokens` | None | Own Tokens | Own Tokens | Own Tokens | Own Tokens | Audit |
| `notifications` | None | Own Alerts | Own Alerts | Own Alerts | Own Alerts | Audit |
| `platform_admins`| None | None | None | None | None | Self View |
| `audit_logs` | None | None | None | None | Own Business | Full Access |

## 4. Concurrency Protection & Locking
- **`SELECT ... FOR UPDATE`**: In `join_queue`, the target queue row is locked to guarantee sequential ticket numbers (`daily_counter + 1`) without race conditions.
- **`SELECT ... FOR UPDATE SKIP LOCKED`**: In `call_next_customer`, the oldest waiting ticket is atomically claimed by the calling counter staff, guaranteeing that two concurrent staff desks cannot call the same patient.
- **Unique Partial Indexes**: `uq_active_ticket_per_customer_queue` prevents parallel calls from creating duplicate active tickets for the same patient.
