# QueueLess Phase 8 — Remediation Log

| Issue ID | Severity | Component | Description | Fix Applied | Verification Evidence | Remaining Risk |
|---|---|---|---|---|---|---|
| `P8-SEC-01` | **Critical** | `supabase/functions/dispatch-notification/index.ts` | Auth check allowed any `Bearer ` prefix token to pass header check | Enforced exact `authHeader !== 'Bearer ' + serviceRoleKey` | `verify_phase8_security.py` PASS | Low (requires `SUPABASE_SERVICE_ROLE_KEY` set in Supabase) |
| `P8-BUG-01` | **High** | `supabase/functions/dispatch-notification/index.ts` | Typo `RSASSA-PKKCS1-v1_5` in WebCrypto `importKey` would fail FCM HTTP v1 OAuth2 | Corrected to `RSASSA-PKCS1-v1_5` | `verify_phase8_security.py` PASS | Low (needs live FCM credentials test) |
| `P8-SEC-02` | **Medium** | `supabase/migrations/20261207000024` | Privileged `SECURITY DEFINER` RPCs lacked explicit `REVOKE ALL FROM PUBLIC, anon` | Added explicit `REVOKE ALL` and scoped `GRANT EXECUTE` | `validate_migrations.py` & `verify_phase8_security.py` PASS | Low |
| `P8-PERF-01` | **Medium** | `dashboard/vite.config.ts` & `admin-dashboard/vite.config.ts` | Monolithic `976.93 kB` JS bundle & default sourcemaps | Added `manualChunks` & `sourcemap: false` | `npm run build` (`113.17 kB` app chunk, 0 warnings) | None |
| `P8-CICD-01` | **Medium** | `.github/workflows/ci.yml` | No automated CI validation pipeline | Created GitHub Actions workflow for migrations, security tests, `npm audit`, builds, and Flutter | `verify_phase8_security.py` PASS | None |
| `P8-DEP-01` | **Medium** | `dashboard/` & `admin-dashboard/` | 4 `npm audit` advisories (`vite`, `esbuild`, `react-router-dom`) | Documented in `PHASE_8_SECURITY_AUDIT.md`; major upgrades deferred | `npm audit --json` | Moderate/High until major upgrade |
