# QueueLess Phase 9 — Rollback & Incident Response Plan

## 1. Reversibility Matrix
| Component | Reversible? | Rollback Procedure |
|---|---|---|
| **Web Dashboards (`dashboard/`, `admin-dashboard/`)** | Yes | Re-promote previous immutable build artifact in hosting provider (Vercel/Cloudflare Pages). |
| **Flutter Mobile Release** | Partial | Halt staged Google Play / App Store rollout immediately; publish hotfix build. |
| **Edge Functions** | Yes | Re-deploy previous Git commit of `supabase/functions/<name>`. |
| **Database Migrations** | Forward-Fix Only | Do **not** run destructive down-migrations on production. Issue a forward-fix SQL migration (`025+`) or restore from Supabase PITR backup. |

## 2. Security Incident Response
- **Secret Compromise**: Immediately rotate `sb_secret` / `service_role` and `FIREBASE_SERVICE_ACCOUNT` keys; redeploy Edge Functions.
- **Compromised Admin Account**: Revoke `platform_admins.is_active = FALSE` via SQL / another active admin (`admin_manage_platform_admin` RPC), inspect `audit_logs`, and invalidate sessions.
- **Storage Incident**: Inspect `audit_logs` for `verification_document_accessed` events; revoke/rotate signed URLs by rotating JWT secret if required.
