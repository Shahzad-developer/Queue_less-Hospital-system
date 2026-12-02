# QueueLess Phase 7 — Test Report

| Test Suite | Scope | Result | Evidence |
|---|---|---|---|
| `supabase/tests/validate_migrations.py` | 23 migrations, 25 tables, 25 RLS activations, 33 RPCs, Realtime | **Passed** | Exit code 0 (100% pass) |
| `supabase/tests/verify_phase7_e2e.py` | Secret hygiene, cross-module RPC alignment, `user_profiles.id` alignment, `AdminLayout` guard, real analytics | **Passed** | 4/4 checks passed |
| `supabase/tests/verify_phase6.py` | Migration 022 KYC/storage/last-admin guard, `admin-provision` Edge Function, 12 Admin pages | **Passed** | 3/3 checks passed |
| `supabase/tests/verify_phase5.py` | Migration 021, `dispatch-notification` HTTP v1, Flutter & Dashboard notifications | **Passed** | 4/4 checks passed |
| `dashboard/tests/verify_phase4.py` | 19 Dashboard pages/modals, RBAC, 12 RPCs, Realtime, state machine | **Passed** | 5/5 checks passed |
| `mobile/test/run_tests.py` | Overpass hospital-only filter, Haversine distance, queue ticket state | **Passed** | 4/4 suites passed |
| `dashboard` (`tsc -b && vite build`) | TypeScript compilation & Vite production bundle | **Passed** | Exit code 0 |
| `admin-dashboard` (`tsc -b && vite build`) | TypeScript compilation & Vite production bundle | **Passed** | Exit code 0 |
| `flutter analyze` / `flutter test` | Live Dart compiler & widget/integration tests | **Blocked** | `flutter` SDK not installed on host `PATH` |
| Live PostgreSQL / FCM device push | Runtime SQL RLS execution & physical device push | **Not Tested** | Requires linked Supabase project & Firebase credentials |
