# QueueLess Business Dashboard: Hospital Management & Live Operations

The QueueLess Business Dashboard is a full-featured web application designed for hospital administrators, clinical managers, and front-desk / triage counter staff to manage departments, services, counters, staff roles, and live patient queue operations in real time.

---

## 1. Architecture & Tech Stack

- **Framework**: React 18 / 19 with Vite and TypeScript
- **Styling**: Tailwind CSS with custom healthcare color palette and Lucide React icons
- **State & Data Fetching**: TanStack React Query (`@tanstack/react-query`) with automatic background caching and cache invalidation
- **Backend & Database**: Supabase PostgreSQL with Row Level Security (RLS)
- **Live Updates**: Supabase Realtime WebSocket client (`useRealtimeQueue` hook) listening to `postgres_changes` on `queue_tickets`, `ticket_events`, and `counters`
- **Concurrency & Transaction Safety**: All operational state changes pass through transactional PostgreSQL RPC functions utilizing `FOR UPDATE SKIP LOCKED` to prevent double-calling, out-of-order serving, or race conditions.

---

## 2. Role-Based Access Control (RBAC)

The dashboard enforces role-based capabilities across 3 hospital tiers:

| Feature / Screen | Hospital Owner | Hospital Manager | Counter Staff |
| :--- | :---: | :---: | :---: |
| **Live Overview & Metrics** | Full Access | Full Access | Counter View |
| **Queue Operations** | Full Control | Full Control | Call, Serve, Complete, Skip, No-show |
| **Patient Directory** | Full Access | Full Access | Read-Only |
| **Departments** | Create, Edit, Toggle | Create, Edit, Toggle | Hidden |
| **Services** | Create, Edit, Toggle | Create, Edit, Toggle | Hidden |
| **Counters** | Create, Edit, Assign | Create, Edit, Assign | Assigned Counter Only |
| **Staff & Roles** | Invite, Roles, Revoke | View & Assign | Hidden |
| **Analytics & Trends** | Full Access | Department-Level | Hidden |
| **Audit Trail** | Complete Tenant Logs | Hidden | Hidden |
| **Hospital Settings** | Full Access | Read-Only | Hidden |

---

## 3. Live Queue Operational State Machine

```
[ WAITING ] ──── (Staff calls next) ───> [ CALLED ]
     │                                       │
     │ (Patient cancels)                     ├──── (Patient arrives) ───> [ SERVING ]
     ▼                                       │                               │
[ CANCELLED ]                                ├──── (Patient skips)           ├──── (Service complete)
                                             │         ▼                     ▼
                                             │    [ SKIPPED ]          [ COMPLETED ]
                                             │
                                             └──── (Patient absent)
                                                       ▼
                                                  [ NO_SHOW ]
```

### Transactional RPC Functions Utilized:
1. `call_next_customer(p_counter_id, p_queue_id, p_business_id)`:
   - Locks the next waiting ticket using `FOR UPDATE SKIP LOCKED`.
   - Transitions status to `called`.
   - Assigns counter ID and logs a `ticket_events` audit record.
2. `start_serving(p_ticket_id)`:
   - Verifies ticket is in `called` status.
   - Transitions status to `serving`, setting `serving_started_at`.
3. `complete_ticket(p_ticket_id, p_notes)`:
   - Transitions status to `completed`, recording duration and audit log.
4. `skip_ticket(p_ticket_id, p_reason)`:
   - Moves ticket to skipped pool, updates counter state.
5. `mark_no_show(p_ticket_id, p_reason)`:
   - Marks ticket as `no_show` after timeout, releasing the counter.
6. `cancel_ticket(p_ticket_id, p_reason)`:
   - Cancels customer ticket with reason.

---

## 4. Key Screens & Features

1. **Overview Dashboard (`/`)**:
   - Live KPI cards: Total Patients Today, Waiting Customers, Currently Serving, Completed Tickets, Average Wait Time, Average Service Time.
   - Live Activity Feed with recent queue transactions.
   - Quick Action links to initiate queue calls, invite staff, or add departments.

2. **Queue Operations Desk (`/queues`)**:
   - Interactive Counter selector showing assigned staff and counter state.
   - Serving Desk with action buttons: **Call Next**, **Start Serving**, **Complete**, **Skip**, and **No Show**.
   - Live Waiting Queue Table displaying ticket numbers, patient names, service types, wait times, and current positions.
   - Real-time reactive updates via WebSocket without page refreshes.

3. **Departments & Services (`/departments`, `/services`)**:
   - Comprehensive CRUD modal workflows to configure medical departments (Emergency, OPD, Pediatrics, Cardiology, etc.).
   - Service duration definitions (estimated service minutes) to calculate accurate customer wait estimates.

4. **Counters & Staffing (`/counters`, `/staff`)**:
   - Desk/Counter assignment to active medical personnel.
   - Staff invitation via email with role assignment (`owner`, `manager`, `staff`).
   - Counter status toggling (Active, Paused, Inactive).

5. **Analytics & Reports (`/analytics`)**:
   - Hourly patient traffic and service volume bar charts.
   - Department workload distribution pie charts.
   - Efficiency benchmarks (Wait times vs Service durations).

6. **Audit Trail (`/audit-logs`)**:
   - Complete immutable audit history tracking actor ID, action type, entity, timestamp, and metadata for HIPAA/regulatory compliance.
