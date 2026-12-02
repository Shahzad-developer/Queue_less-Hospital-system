# QueueLess Phase 7 — Project Audit

## 1. Inspected Architecture
1. **Customer Mobile (`mobile/`)**: Flutter + Dart, Riverpod, GoRouter, Supabase Flutter, `flutter_map` + OpenStreetMap Overpass API, Firebase Messaging + Local Notifications.
2. **Hospital Business Dashboard (`dashboard/`)**: React 18 + Vite + TypeScript + Tailwind CSS + TanStack Query + Recharts + Supabase JS (Note: uses Vite SPA architecture rather than Next.js, preserved as instructed).
3. **Super Admin Control Center (`admin-dashboard/`)**: React 18 + Vite + TypeScript + Tailwind CSS + TanStack Query + Supabase JS.
4. **Backend (`supabase/`)**: 23 ordered PostgreSQL migrations (25 tables, 25 RLS activations, 33 RPC functions, Realtime publication) + Deno Edge Functions (`dispatch-notification`, `admin-provision`).

---

## 2. Issues Identified & Fixed During Phase 7 Audit
| # | Component | Issue Found | Resolution Applied |
|---|---|---|---|
| 1 | `user_profiles` PK mismatch | `admin_toggle_user_suspension`, `admin-provision`, and `UsersPage.tsx` referenced `user_profiles.user_id`, whereas `003_user_profiles.sql` defines primary key as `id`. | Created Migration `023` (`WHERE id = p_target_user_id`), updated `admin-provision/index.ts` (`.eq('id', ...)`), and updated `UsersPage.tsx` (`u.id`). |
| 2 | Super Admin Route Guard | `AdminLayout.tsx` rendered `<Outlet />` without verifying an active `platform_admins` session. | Added `verifyAdminSession()` check in `AdminLayout.tsx` redirecting unauthenticated/non-admin users to `/login`. |
| 3 | Hospital Analytics Mocks | `dashboard/src/pages/AnalyticsPage.tsx` displayed hardcoded arrays (`dailyVolumeTrends`, `94.8%`) instead of real database records. | Added `get_hospital_analytics_breakdown` RPC in Migration `023` and wired `AnalyticsPage.tsx` to real Supabase queries with empty states. |
| 4 | Production Fallback Mocks | `dashboard/src/services/api.ts` returned hardcoded demo arrays whenever database returned empty results or errors. | Gated demo fallbacks behind `VITE_ENABLE_DEMO_FALLBACK === 'true'`, returning `[]` / `0` in production. |

---

## 3. Remaining Environment Constraints
- **Flutter SDK & Docker**: Neither `flutter` nor `docker` is installed on the host Windows `PATH`. Mobile Dart analysis/tests and live PostgreSQL/Edge Function container execution remain unexecuted locally until run on a machine with Flutter SDK + Supabase CLI/Docker.
