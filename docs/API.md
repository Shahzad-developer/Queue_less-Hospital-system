# API Specification & PostgreSQL RPC Functions - QueueLess

All state mutations in QueueLess are handled by secure PostgreSQL RPC functions with `SECURITY DEFINER` and a fixed `search_path = public, auth, pg_temp;`.

## 1. 20 Core PostgreSQL RPC Functions

### 1. `create_business`
- **Parameters**: `p_name` (TEXT), `p_slug` (TEXT), `p_business_type` (business_type), `p_address` (TEXT), `p_latitude` (FLOAT), `p_longitude` (FLOAT), `p_phone` (TEXT), `p_email` (TEXT), `p_website` (TEXT), `p_timezone` (TEXT)
- **Authorization**: Authenticated user.
- **Action**: Inserts business in `pending` status and grants caller `owner` role.
- **Returns**: `UUID` of the created business.

### 2. `invite_business_member`
- **Parameters**: `p_business_id` (UUID), `p_email` (TEXT), `p_role` (business_role)
- **Authorization**: Owner or Manager of `p_business_id`. (Managers cannot invite Owners).
- **Returns**: `UUID` of invitation record.

### 3. `accept_business_invitation`
- **Parameters**: `p_invitation_token_hash` (TEXT)
- **Authorization**: Authenticated user.
- **Returns**: JSON object `{ success: true, business_id, role }`.

### 4. `create_department`
- **Parameters**: `p_business_id` (UUID), `p_name` (TEXT), `p_description` (TEXT)
- **Authorization**: Owner or Manager of `p_business_id`.
- **Returns**: `UUID` of department.

### 5. `create_service`
- **Parameters**: `p_business_id` (UUID), `p_department_id` (UUID), `p_name` (TEXT), `p_description` (TEXT), `p_estimated_service_minutes` (INT)
- **Authorization**: Owner or Manager of `p_business_id`.
- **Returns**: `UUID` of service.

### 6. `create_counter`
- **Parameters**: `p_business_id` (UUID), `p_department_id` (UUID), `p_name` (TEXT), `p_counter_number` (TEXT)
- **Authorization**: Owner or Manager of `p_business_id`.
- **Returns**: `UUID` of counter.

### 7. `assign_counter_staff`
- **Parameters**: `p_business_id` (UUID), `p_counter_id` (UUID), `p_staff_user_id` (UUID)
- **Authorization**: Owner or Manager of `p_business_id`.
- **Returns**: `BOOLEAN`.

### 8. `create_queue`
- **Parameters**: `p_business_id` (UUID), `p_department_id` (UUID), `p_service_id` (UUID), `p_counter_id` (UUID), `p_queue_name` (TEXT), `p_prefix` (TEXT)
- **Authorization**: Owner or Manager of `p_business_id`.
- **Returns**: `UUID` of queue.

### 9. `join_queue` (Concurrency-Safe)
- **Parameters**: `p_queue_id` (UUID), `p_idempotency_key` (TEXT)
- **Authorization**: Authenticated customer.
- **Action**: Row lock on queue, checks active tickets, generates atomic ticket number, logs join event.
- **Returns**: JSON object `{ ticket_id, ticket_number, position, estimated_wait_minutes, status }`.

### 10. `get_ticket_status`
- **Parameters**: `p_ticket_id` (UUID)
- **Authorization**: Ticket customer OR staff of business.
- **Returns**: Detailed ticket progress JSON.

### 11. `get_queue_position`
- **Parameters**: `p_ticket_id` (UUID)
- **Returns**: `INT` representing patients ahead in queue.

### 12. `call_next_customer` (Concurrency-Safe)
- **Parameters**: `p_business_id` (UUID), `p_counter_id` (UUID), `p_queue_id` (UUID)
- **Authorization**: Staff/Manager/Owner of `p_business_id`.
- **Action**: `SELECT ... FOR UPDATE SKIP LOCKED` claims oldest waiting ticket, dispatches FCM notification.
- **Returns**: JSON object of called ticket or message if queue empty.

### 13. `start_serving`
- **Parameters**: `p_ticket_id` (UUID)
- **Authorization**: Staff of business.
- **Action**: Transitions status from `called` to `serving`.
- **Returns**: `BOOLEAN`.

### 14. `complete_ticket`
- **Parameters**: `p_ticket_id` (UUID), `p_notes` (TEXT)
- **Authorization**: Staff of business.
- **Action**: Transitions status from `serving` to `completed`, updates rolling queue service duration average.
- **Returns**: `BOOLEAN`.

### 15. `skip_ticket`
- **Parameters**: `p_ticket_id` (UUID), `p_reason` (TEXT)
- **Authorization**: Staff of business.
- **Returns**: `BOOLEAN`.

### 16. `mark_no_show`
- **Parameters**: `p_ticket_id` (UUID), `p_reason` (TEXT)
- **Authorization**: Staff of business.
- **Returns**: `BOOLEAN`.

### 17. `cancel_ticket`
- **Parameters**: `p_ticket_id` (UUID), `p_reason` (TEXT)
- **Authorization**: Ticket customer OR staff of business. Only allowed if `waiting` or `called`.
- **Returns**: `BOOLEAN`.

### 18. `pause_queue`
- **Parameters**: `p_queue_id` (UUID)
- **Authorization**: Manager or Owner.
- **Returns**: `BOOLEAN`.

### 19. `resume_queue`
- **Parameters**: `p_queue_id` (UUID)
- **Authorization**: Manager or Owner.
- **Returns**: `BOOLEAN`.

### 20. `get_queue_statistics`
- **Parameters**: `p_business_id` (UUID), `p_start_date` (TIMESTAMPTZ), `p_end_date` (TIMESTAMPTZ)
- **Authorization**: Staff/Manager/Owner of business OR Platform Admin.
- **Returns**: JSON object with total queued, waiting, serving, completed, cancelled, average wait, and service durations.
