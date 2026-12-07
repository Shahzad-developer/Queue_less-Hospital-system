# QueueLess Phase 8 — Initial Technical Audit

## 1. Current Architecture
- **Customer Mobile (`mobile/`)**: Flutter/Dart, Riverpod, GoRouter, `supabase_flutter`, `flutter_map` + OpenStreetMap Overpass API, Firebase Messaging.
- **Hospital Dashboard (`dashboard/`)**: React 18 + Vite + TypeScript + Tailwind CSS + TanStack Query + Recharts.
- **Super Admin Control Center (`admin-dashboard/`)**: React 18 + Vite + TypeScript + Tailwind CSS + TanStack Query.
- **Backend (`supabase/`)**: 24 PostgreSQL migrations, 25 tables, 25 RLS policies, 33 RPCs, private Storage bucket `hospital-verification-docs`, Realtime publication, and Deno Edge Functions (`dispatch-notification`, `admin-provision`).

## 2. Existing Security Controls & Gaps Found
- **Existing**: RLS enabled on all 25 tables, `FOR UPDATE SKIP LOCKED` on `call_next_customer`, idempotency keys on `join_queue`, private KYC storage bucket with 5-min signed URLs, last-admin guard.
- **Gaps Discovered**:
  1. `dispatch-notification` accepted arbitrary `Bearer <token>` headers instead of strictly matching `SUPABASE_SERVICE_ROLE_KEY`.
  2. `dispatch-notification` had a typo (`RSASSA-PKKCS1-v1_5`) in WebCrypto `importKey` for Google OAuth2 JWT signing.
  3. Privileged `SECURITY DEFINER` RPCs lacked explicit `REVOKE ALL FROM PUBLIC, anon` statements.
  4. `npm audit` reported 4 vulnerabilities (`2 moderate`, `2 high`, `0 critical`) in `vite`, `esbuild`, `react-router`, and `react-router-dom`.
  5. No `.github/workflows` CI/CD pipeline existed.
  6. Vite production bundles exceeded 500 kB (`976.93 kB` in `dashboard/`, `511.96 kB` in `admin-dashboard/`).
