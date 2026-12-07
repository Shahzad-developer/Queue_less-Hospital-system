# QueueLess Phase 9A — Gate A: Supabase Secret Rotation

**Gate A Status:** **BLOCKED (Human Action Required)**

## 1. Repository & Client Hygiene Inspection
- Scanned `mobile/lib`, `dashboard/src`, `admin-dashboard/src`, `dashboard/.env`, `admin-dashboard/.env`, `dashboard/.env.example`, and `admin-dashboard/.env.example`.
- **Result**: Zero `sb_secret_` or `SUPABASE_SERVICE_ROLE_KEY` values exist in client code, `.env` files, or Git history.

## 2. Human Rotation Checklist
1. Open **Supabase Dashboard → Project Settings → API Keys** (`liokymyjqyurwhxvheml`).
2. Revoke/rotate the exposed `sb_secret_...` key.
3. Confirm Supabase Edge Functions (`dispatch-notification`, `admin-provision`) automatically receive the updated `SUPABASE_SERVICE_ROLE_KEY` (or re-set via `npx supabase secrets set` if using a custom secret).
4. Verify the old key returns `401 Unauthorized` when tested against a privileged endpoint (do not print the new key in chat or commit it).
