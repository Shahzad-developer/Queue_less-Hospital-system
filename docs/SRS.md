# Software Requirements Specification (SRS) - QueueLess

## 1. Introduction
QueueLess is an enterprise-grade multi-tenant healthcare queue management platform. It allows patients/customers to discover nearby hospitals via real geospatial queries (OpenStreetMap / Overpass API), join virtual queues at registered healthcare facilities, monitor their queue status and wait times in real time, and receive timely notifications when their turn arrives.

Healthcare organizations manage their queues, departments, counters, and staff through a secure web dashboard with role-based access control (Owner, Manager, Staff). Platform operators manage subscriptions, verifications, and compliance through a dedicated Platform Admin portal.

## 2. User Roles and Personas

| Role | Interface | Description & Permissions |
|------|-----------|---------------------------|
| **Patient / Customer** | Mobile (Flutter) | Discovers nearby hospitals, views departments & services, joins queues, tracks live ticket position, receives FCM push updates, cancels tickets. |
| **Hospital Staff** | Business Web Dashboard | Operates assigned counter, calls next patient, starts serving, marks completion, handles no-shows and skips. |
| **Hospital Manager** | Business Web Dashboard | Configures queues, operating hours, counters, assigns staff, views real-time operational metrics. |
| **Hospital Owner** | Business Web Dashboard | Organization administration, hospital profile, department setup, member invitations, subscription management. |
| **Platform Admin** | Platform Admin Portal | System-wide oversight, business KYC/verification, tenant suspension/activation, global analytics, audit log audits. |

## 3. Functional Requirements

### 3.1 Hospital Discovery
- **FR-1.1**: The mobile app must request runtime GPS permissions with a clear justification dialog.
- **FR-1.2**: Must query OpenStreetMap via Overpass API for real hospitals (`amenity=hospital`, `healthcare=hospital`).
- **FR-1.3**: Must strictly exclude pharmacies, clinics, dental practices, private doctor offices, and diagnostic labs from hospital discovery.
- **FR-1.4**: Must calculate geodesic distances (Haversine formula) and sort nearest-first with selectable search radius (5km, 10km, 25km, 50km).
- **FR-1.5**: Must distinguish between map-discovered external hospitals and verified QueueLess registered hospitals. Virtual queue joining is only allowed for registered hospitals.

### 3.2 Virtual Queue Engine
- **FR-2.1**: Customers can join active queues when authenticated, receiving an atomic sequential ticket number (e.g., `A-014`).
- **FR-2.2**: Customers cannot hold multiple active tickets in the same queue simultaneously.
- **FR-2.3**: Queue state transitions follow a strict lifecycle: `waiting` -> `called` -> `serving` -> `completed` (or `skipped`, `no_show`, `cancelled`).
- **FR-2.4**: Concurrency-safe queue operations prevent duplicate calls using row locks (`SELECT ... FOR UPDATE`).
- **FR-2.5**: Estimated waiting times dynamically compute from historical average service durations per service.

### 3.3 Business Web Management
- **FR-3.1**: Role-based access control (Owner, Manager, Staff) enforced at UI and database RLS levels.
- **FR-3.2**: Real-time counter dashboard updating automatically via Supabase Realtime when tickets are queued or updated.
- **FR-3.3**: Comprehensive analytics: daily customer throughput, average waiting time, counter efficiency, peak load hours.

### 3.4 Platform Administration
- **FR-4.1**: Independent platform portal for SaaS administrators.
- **FR-4.2**: Organization verification workflow: approve/reject hospital registration.
- **FR-4.3**: Organization suspension and activation capabilities.
- **FR-4.4**: Global audit log monitoring for compliance and security forensics.

## 4. Non-Functional Requirements
- **NFR-1 (Security)**: Strict multi-tenant isolation via PostgreSQL Row Level Security (RLS) on `business_id`.
- **NFR-2 (Reliability)**: Zero-trust database transactions; queue state logic executed exclusively via PostgreSQL RPC functions or Edge Functions.
- **NFR-3 (Performance)**: Queue operations respond in <200ms under concurrent loads.
- **NFR-4 (Scalability)**: Monorepo design allows horizontal extension to other business verticals (banking, civic offices, salons).
