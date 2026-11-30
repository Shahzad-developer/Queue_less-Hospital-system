# API Specification & PostgreSQL RPC Functions - QueueLess

All state mutations in QueueLess are handled by secure PostgreSQL RPC functions with `SECURITY DEFINER` and a fixed `search_path = public, extensions`.

## 1. Core RPC Functions

### 1.1 `create_business`
- **Parameters**: `name` (TEXT), `category` (TEXT), `address` (TEXT), `latitude` (FLOAT), `longitude` (FLOAT), `phone_number` (TEXT), `website` (TEXT)
- **Authorization**: Authenticated user.
- **Action**: Creates a new business record and sets caller as `owner` in `business_members`.
- **Returns**: `UUID` of the newly created business.

### 1.2 `join_queue`
- **Parameters**: `p_queue_id` (UUID)
- **Authorization**: Authenticated customer.
- **Action**:
  - Validates queue is active and not paused.
  - Verifies user does not already hold an active ticket (`waiting`, `called`, `serving`) in this queue.
  - Generates the next sequential ticket atomically (`prefix` + padded number).
  - Calculates initial estimated wait time.
  - Logs `ticket_events`.
- **Returns**: `queue_tickets` record.

### 1.3 `call_next_customer`
- **Parameters**: `p_counter_id` (UUID), `p_queue_id` (UUID)
- **Authorization**: Authenticated Staff/Manager/Owner of the tenant owning the counter.
- **Action**:
  - Locks and claims the oldest `waiting` ticket (`FOR UPDATE SKIP LOCKED`).
  - Updates ticket status to `called`, assigns `counter_id` and `served_by_user_id`.
  - Dispatches realtime event and notifies FCM via trigger/event.
- **Returns**: `queue_tickets` record or NULL if queue empty.

### 1.4 `start_serving`
- **Parameters**: `p_ticket_id` (UUID)
- **Authorization**: Staff assigned to the ticket.
- **Action**: Transitions status from `called` to `serving` and records `serving_started_at`.

### 1.5 `complete_ticket`
- **Parameters**: `p_ticket_id` (UUID)
- **Authorization**: Staff serving the ticket.
- **Action**: Transitions status from `serving` to `completed`, records `completed_at`, calculates duration.

### 1.6 `skip_ticket` / `mark_no_show`
- **Parameters**: `p_ticket_id` (UUID), `p_reason` (TEXT)
- **Authorization**: Staff serving or calling the ticket.
- **Action**: Transitions status to `skipped` or `no_show`.

### 1.7 `cancel_ticket`
- **Parameters**: `p_ticket_id` (UUID), `p_reason` (TEXT)
- **Authorization**: Ticket owner (customer) or Business Staff.
- **Action**: Transitions status to `cancelled`. Only permitted if ticket is currently `waiting` or `called`.

### 1.8 `get_queue_statistics`
- **Parameters**: `p_business_id` (UUID), `p_start_date` (TIMESTAMPTZ), `p_end_date` (TIMESTAMPTZ)
- **Authorization**: Member of `p_business_id` or Platform Admin.
- **Returns**: Aggregated JSON containing total queued, served, cancelled, average wait duration, and counter breakdown.
