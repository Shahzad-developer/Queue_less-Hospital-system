# System Architecture - QueueLess

## 1. High-Level Architecture Overview

QueueLess employs a modern multi-tenant cloud architecture decoupled into mobile, web dashboards, and a serverless Supabase backend with PostgreSQL.

```
                           +---------------------------+
                           |   OpenStreetMap / Overpass|
                           |   (Live Hospital Data)    |
                           +-------------+-------------+
                                         ^
                                         | Overpass QL / HTTPS
                                         v
+------------------------+       +------------------------+       +------------------------+
|  Customer Mobile App   |       | Business Web Dashboard |       | Platform Admin Portal  |
|     (Flutter/Dart)     |       | (React/Vite/TS/Tailwind)       | (React/Vite/TS/Tailwind)|
+-----------+------------+       +-----------+------------+       +-----------+------------+
            |                                |                                |
            | HTTPS / WSS                    | HTTPS / WSS                    | HTTPS / WSS
            +--------------------------------+--------------------------------+
                                         |
                                         v
                         +-------------------------------+
                         |        Supabase Cloud         |
                         |  - Auth (JWT / Roles)         |
                         |  - Edge Functions (Deno)      |
                         |  - Realtime WebSockets        |
                         |  - Storage (Hospital Assets)  |
                         +---------------+---------------+
                                         |
                                         v
                         +-------------------------------+
                         |     PostgreSQL Database       |
                         |  - Multi-tenant RLS           |
                         |  - Concurrency-safe RPCs      |
                         |  - Row-level Locks            |
                         |  - Audit Log Triggers         |
                         +---------------+---------------+
                                         |
                                         v
                         +-------------------------------+
                         | Firebase Cloud Messaging (FCM)|
                         |   (Push Notifications)        |
                         +-------------------------------+
```

## 2. Multi-Tenant Isolation Strategy

1. **Logical Separation by Tenant ID (`business_id`)**:
   Every domain entity (departments, services, counters, queues, tickets, events) contains a foreign key to `businesses(id)`.
2. **Row Level Security (RLS)**:
   PostgreSQL enforces security at the engine level:
   - Customers can view their own profile and active tickets.
   - Staff/Managers/Owners are granted access only if an authenticated record exists in `business_members` matching `business_id` and the required `role`.
   - Platform Admins operate via dedicated privileged security definer policies or trusted service role calls.
3. **Zero-Trust Client Principle**:
   Clients never perform direct `UPDATE queue_tickets SET status = 'serving'`. All state modifications must pass through PostgreSQL RPC functions (`join_queue`, `call_next_customer`, etc.) which validate session identities (`auth.uid()`), tenant memberships, and valid transition rules.

## 3. Concurrency & Rollover Architecture

- **Row-Level Locking**: `call_next_customer` queries the next waiting ticket using `SELECT id FROM queue_tickets WHERE ... ORDER BY ticket_number ASC FOR UPDATE SKIP LOCKED LIMIT 1`. This prevents race conditions where two counter staff members call the same customer.
- **Atomic Daily Sequence**: Daily ticket sequences (`A-001`, `A-002`) are calculated with atomic counter sequences or transactional locking per queue and reset automatically based on the business's configured timezone.

## 4. Technology Stack Justification
- **Flutter**: Single codebase for high-performance iOS and Android healthcare apps with Material 3 design and offline-first caching.
- **Riverpod**: Compile-safe, declarative state management avoiding boilerplate.
- **React + Vite + Tailwind**: High-productivity, type-safe web dashboards with sub-second HMR and minimal bundle footprint.
- **Supabase**: PostgreSQL with built-in JWT authentication, Realtime engine for zero-polling ticket updates, and secure Edge Functions for FCM push dispatch.
