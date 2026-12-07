# QueueLess Phase 9A — Initial Repository & Blocker Audit

**Branch:** `master`  
**Starting Commit:** `0207e1c` (`chore(phase-9): complete release gate inspection, env templates, gated CI/CD, and production readiness docs`)  
**Git Working Tree:** Clean before Phase 9A remediation.

## State of Phase 8 / Phase 9 Blockers at Start of Phase 9A
1. **Gate A (Supabase Secret Rotation)**: **BLOCKED** — Exposed `sb_secret_...` key awaits rotation in Supabase Dashboard. Git history scan (`git log --all -S "sb_secret_" --oneline`) confirmed only documentation text references the prefix; zero real secret values exist in Git history or client bundles.
2. **Gate B (Migration 024)**: **BLOCKED (Ready to Deploy)** — `npx supabase migration list --linked` confirmed `001`–`023` applied on `liokymyjqyurwhxvheml`; `20261207000024` is local-only (`remote: ""`).
3. **Gate C (`dispatch-notification` Edge Function)**: **BLOCKED (Ready to Deploy)** — Local code has exact service-role auth and `RSASSA-PKCS1-v1_5` fixes; production redeploy awaits authorization.
4. **Gate D (4 npm Advisories)**: **REMEDIATING IN PHASE 9A** — Upgrading `react-router-dom` and `vite` in `dashboard/` and `admin-dashboard/` and running full regression builds.
5. **Gate E (Flutter Validation)**: **BLOCKED ON LOCAL HOST** — `flutter` CLI not installed on Windows host (`PATH` or standard `C:\flutter` / `C:\src\flutter` directories). Note: `mobile/android/app/build.gradle` is not yet generated (`flutter create .` required on Flutter workstation).
6. **Gate F (Firebase / FCM)**: **BLOCKED** — `mobile/android/app/google-services.json` and `mobile/ios/Runner/GoogleService-Info.plist` are absent; `FIREBASE_SERVICE_ACCOUNT` and physical-device testing pending.
7. **Gate G (Privacy & Operational Policies)**: **PREPARED FOR LEGAL REVIEW** — Policy requirements and retention schedules documented in `docs/PHASE_9A_PRIVACY_POLICY_REVIEW.md`.
