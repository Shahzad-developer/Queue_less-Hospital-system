# QueueLess Phase 8 — Backup & Disaster Recovery Plan

## 1. Database & Storage Backups (Human Operator Verification Required)
- **Supabase Managed Backups**: Verify daily automated backup schedule and Point-in-Time Recovery (PITR) enablement in Supabase Dashboard -> Project Settings -> Database -> Backups before production launch.
- **Private KYC Documents (`hospital-verification-docs`)**: Storage objects are not included in SQL `pg_dump` exports; enable periodic bucket replication/sync to an encrypted secondary archive.

## 2. Migration & Incident Recovery Procedure
1. **Schema Recovery**: Re-apply ordered migrations `001` through `024` using `npx supabase db push --linked` on a clean recovery database.
2. **Secret Compromise / Incident Response**:
   - Rotate Supabase `service_role` / `sb_secret` keys in Project Settings -> API Keys.
   - Rotate `FIREBASE_SERVICE_ACCOUNT` in Google Cloud Console & `supabase secrets set`.
   - Revoke compromised `platform_admins` or `business_members` rows via SQL / Super Admin Control Center and inspect `public.audit_logs`.
