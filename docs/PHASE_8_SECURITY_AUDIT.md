# QueueLess Phase 8 — Security Audit & Dependency Report

## 1. Authentication, Authorization & Multi-Tenant Isolation
- **RLS Coverage**: 25/25 tables have `ROW LEVEL SECURITY` enabled (`validate_migrations.py` passed).
- **RPC Hardening (Migration 024)**: Explicit `REVOKE ALL ... FROM PUBLIC, anon` applied to `create_queue_notification` (restricted to `service_role` only) and Super Admin RPCs (`review_hospital_verification`, `admin_toggle_user_suspension`, `admin_manage_platform_admin`, `update_platform_settings`).
- **Edge Function Hardening**: `dispatch-notification` now enforces exact `authHeader === 'Bearer ' + serviceRoleKey` match. `admin-provision` verifies caller JWT via `supabaseAdmin.auth.getUser(token)` and checks active `platform_admins` membership.
- **Storage Security**: `hospital-verification-docs` has `public = FALSE`, 10 MB limit, MIME allowlist (`pdf`, `jpeg`, `png`), folder-level RLS, and audited 5-minute signed URLs.

## 2. Secrets Hygiene
- Zero `SERVICE_ROLE`, `FIREBASE_SERVICE_ACCOUNT`, `FCM_SERVER_KEY`, or private keys found in `mobile/lib`, `dashboard/src`, or `admin-dashboard/src` (`verify_phase7_e2e.py` passed).
- **Important Rotation Notice**: A Supabase secret key (`sb_secret_...`) was pasted by the user in chat during setup and must be rotated in Supabase Dashboard before public production launch.

## 3. Dependency Audit (`npm audit --json`)
- **`dashboard/` & `admin-dashboard/`**: 4 vulnerabilities (`0 critical`, `2 high`, `2 moderate`) in `vite`/`esbuild` (dev-server/path traversal) and `react-router`/`react-router-dom` (ReDoS/open-redirect). Remediation requires major-version upgrades (`vite` 8.x, `react-router-dom` 7.x), deferred for controlled regression testing.
- **`mobile/` (`flutter pub outdated`)**: Blocked locally because `flutter` CLI is not installed on the host `PATH` (configured in `.github/workflows/ci.yml`).
