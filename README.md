# QueueLess — Multi-Tenant Healthcare Queue Management Platform

**QueueLess** is a full-stack, multi-tenant virtual queue management platform built for hospitals. It enables patients to discover nearby genuine hospitals via OpenStreetMap, join virtual queues remotely, track live ticket positions, and receive real-time Firebase Cloud Messaging (FCM) push notifications—while hospital staff and platform administrators manage live queues, KYC verification, and analytics from dedicated web portals.

---

## Architecture Overview

```
                        +-----------------------------+
                        |   OpenStreetMap / Overpass  |
                        |   & Nominatim (Discovery)   |
                        +--------------+--------------+
                                       | HTTPS (Read-Only)
                                       v
+------------------+    HTTPS    +-----+------+    HTTPS/WSS   +-------------------------+
| Flutter Mobile   +<----------->+  Supabase  +<-------------->+ Hospital Web Dashboard  |
| (Android / iOS)  |             |  Platform  |                | (React + Vite + TS)     |
+--------+---------+             |            |                +-------------------------+
         ^                       | PostgreSQL |
         | FCM HTTP v1           | 24 Migr.   |    HTTPS/WSS   +-------------------------+
         |                       | 25 RLS Tbl +<-------------->+ Super Admin Control Ctr |
+--------+---------+             | 33 RPCs    |                | (React + Vite + TS)     |
| Firebase Cloud   +<------------+ Edge Funcs |                +-------------------------+
| Messaging (FCM)  |  OAuth2 JWT | Storage    |
+------------------+             +------------+
```

> **Strict Hospital-Only & Verification Separation:** External hospitals discovered via OpenStreetMap are strictly filtered (`amenity=hospital` / `healthcare=hospital`, excluding pharmacies, clinics, labs, and private practices) and are **never** automatically marked as verified QueueLess partners. Only registered organizations approved through the Super Admin KYC workflow (`verification_status = 'verified'`) can operate live virtual queues.

---

## Core Modules

### 1. Customer Mobile Application (`mobile/`)
- **Stack:** Flutter, Dart, Material 3, Riverpod, GoRouter, `supabase_flutter`, `flutter_map`, `geolocator`.
- **Live Hospital Discovery:** Automatic GPS detection with manual location fallback, Haversine distance sorting, radius filters (`5 km`, `10 km`, `25 km`, `50 km`), and multi-mirror Overpass API failover.
- **Virtual Queue Engine:** Atomic ticket generation (`join_queue` RPC with UUID idempotency keys), live position tracking (`get_ticket_status`), ticket history, favorites, and cancellation (`cancel_ticket`).
- **Notifications:** FCM HTTP v1 push notifications (foreground, background, and terminated-state deep linking), multi-device token lifecycle (`register_device_token`, `remove_device_token`), in-app Notification Center with unread badges, and granular notification preferences.

### 2. Hospital Management Dashboard (`dashboard/`)
- **Stack:** React 18, TypeScript, Vite 8, Tailwind CSS, TanStack Query, Recharts, Supabase JS.
- **Role-Based Access Control:** Tailored permissions for **Hospital Owner**, **Hospital Manager**, and **Counter Staff**.
- **Live Queue Operations:** Concurrency-safe counter desk (`call_next_customer` using `FOR UPDATE SKIP LOCKED`, `start_serving`, `complete_ticket`, `skip_ticket`, `mark_no_show`), 1-click starter setup, and Supabase Realtime WebSocket updates.
- **Operations & Analytics:** Department, service, counter, staff invitation, real-time notification center, audit trail, and database-driven analytics (`get_hospital_analytics_breakdown`).

### 3. Super Admin Control Center (`admin-dashboard/`)
- **Stack:** React 18, TypeScript, Vite 8, Tailwind CSS, TanStack Query, Supabase JS.
- **Server-Side Admin Guard:** `AdminLayout` and PostgreSQL RPCs enforce active `public.platform_admins` membership; self-revocation and removal of the last active administrator are blocked.
- **Hospital KYC & Private Storage:** Review verification requests with a configurable 6-point checklist, inspect private documents in `hospital-verification-docs` (`public = FALSE`) via audited 5-minute signed URLs (`admin-provision` Edge Function), and approve, reject, suspend, or restore hospitals.
- **Geo-Discovery & Onboarding:** Live browser GPS + Overpass/Nominatim discovery of nearby real hospitals with 1-click onboarding into `pending` KYC status.

### 4. Backend & Edge Functions (`supabase/`)
- **PostgreSQL Schema:** **24 ordered migrations**, **25 tables** with Row Level Security (RLS) enabled, **33 `SECURITY DEFINER` RPCs**, composite performance indexes, and `supabase_realtime` publications.
- **Edge Functions:**
  - `dispatch-notification`: Strict service-role auth, Google OAuth2 RS256 JWT signing for FCM HTTP v1, user preference checks, exponential backoff retries, delivery attempt tracking, and automatic invalid token cleanup.
  - `admin-provision`: Server-verified Super Admin gateway for KYC decisions, signed document URLs, user suspension, and admin provisioning.

---

## Repository Structure

```text
.
├── mobile/                 # Flutter customer mobile application
├── dashboard/              # Hospital management web dashboard (Vite + React + TS)
├── admin-dashboard/        # Platform Super Admin control center (Vite + React + TS)
├── supabase/
│   ├── migrations/         # 24 ordered PostgreSQL migrations (001 - 024)
│   ├── functions/          # Deno Edge Functions (dispatch-notification, admin-provision)
│   └── tests/              # Migration, security, E2E, and phase verification suites
├── docs/                   # Architecture, API, security, setup, and phase audit docs
└── .github/workflows/      # GitHub Actions CI/CD validation pipeline
```

---

## Quick Start

### Prerequisites
- **Node.js** 20+ & **npm**
- **Python** 3.10+ (for backend/migration verification scripts)
- **Supabase CLI** (`npx supabase`)
- **Flutter SDK** 3.16+ (for `mobile/`)

### 1. Backend Setup (Supabase)
```bash
npx supabase login
npx supabase link --project-ref YOUR_PROJECT_REF
npx supabase db push --linked
npx supabase functions deploy dispatch-notification
npx supabase functions deploy admin-provision
```

### 2. Hospital Management Dashboard (`http://localhost:5173`)
```bash
cd dashboard
cp .env.example .env
# Fill in VITE_SUPABASE_URL and VITE_SUPABASE_ANON_KEY
npm install
npm run dev
```

### 3. Super Admin Control Center (`http://localhost:5174`)
```bash
cd admin-dashboard
cp .env.example .env
# Fill in VITE_SUPABASE_URL and VITE_SUPABASE_ANON_KEY
npm install
npm run dev
```

### 4. Customer Mobile App (`mobile/`)
```bash
cd mobile
flutter pub get
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```

---

## Verification & Testing

Run the automated backend, security, and dashboard validation suites:

```bash
python supabase/tests/validate_migrations.py
python supabase/tests/verify_phase8_security.py
python supabase/tests/verify_phase7_e2e.py
python supabase/tests/verify_phase6.py
python supabase/tests/verify_phase5.py
python dashboard/tests/verify_phase4.py
python mobile/test/run_tests.py
```

Build production bundles & audit dependencies:
```bash
cd dashboard && npm audit && npm run build
cd ../admin-dashboard && npm audit && npm run build
```

---

## Documentation Index
- [System Architecture](docs/ARCHITECTURE.md)
- [Database Schema](docs/DATABASE.md)
- [API & RPC Integration](docs/PHASE_7_API_INTEGRATION.md)
- [Security & Multi-Tenant Isolation](docs/SECURITY.md)
- [Notifications & Firebase Setup](docs/FIREBASE_SETUP.md)
- [Hospital Verification & KYC](docs/HOSPITAL_VERIFICATION.md)
- [Production Readiness & Release Gates](docs/PHASE_9A_FINAL_REPORT.md)
- [Development Status](DEVELOPMENT_STATUS.md)

---

## License
Proprietary — QueueLess Healthcare Platform.
