"""
QueueLess Phase 8 Security & Hardening Verification Suite
Validates:
1. Strict exact service-role auth check in dispatch-notification (no arbitrary Bearer bypass)
2. Valid RSASSA-PKCS1-v1_5 algorithm name for FCM HTTP v1 OAuth2 JWT signing
3. Migration 024 composite performance indexes & REVOKE ALL / GRANT EXECUTE hardening
4. Vite manualChunks & sourcemap: false in both web dashboards
5. GitHub Actions CI workflow configuration
"""

import os

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))

def read(rel_path: str) -> str:
    full = os.path.join(ROOT, rel_path)
    assert os.path.exists(full), f"Missing file: {rel_path}"
    with open(full, "r", encoding="utf-8") as f:
        return f.read()

def test_dispatch_notification_auth_hardening():
    fn = read("supabase/functions/dispatch-notification/index.ts")
    assert "authHeader !== `Bearer ${serviceRoleKey}`" in fn, "dispatch-notification must enforce exact service-role token match"
    assert "RSASSA-PKCS1-v1_5" in fn and "RSASSA-PKKCS1-v1_5" not in fn, "Invalid WebCrypto algorithm typo present"
    print("PASS: dispatch-notification exact service-role auth and RSASSA-PKCS1-v1_5 verified.")

def test_migration_024_indexes_and_grants():
    sql = read("supabase/migrations/20261207000024_phase8_performance_and_security_hardening.sql")
    for item in [
        "idx_queue_tickets_biz_status_pos",
        "idx_queue_tickets_customer_created",
        "idx_audit_logs_biz_created",
        "idx_queues_biz_service_status",
        "REVOKE ALL ON FUNCTION public.create_queue_notification",
        "REVOKE ALL ON FUNCTION public.review_hospital_verification",
        "REVOKE ALL ON FUNCTION public.admin_toggle_user_suspension",
        "REVOKE ALL ON FUNCTION public.admin_manage_platform_admin",
        "REVOKE ALL ON FUNCTION public.update_platform_settings",
    ]:
        assert item in sql, f"Migration 024 missing '{item}'"
    print("PASS: Migration 024 composite indexes and privileged RPC grant restrictions verified.")

def test_vite_optimization_and_cicd():
    dash_vite = read("dashboard/vite.config.ts")
    admin_vite = read("admin-dashboard/vite.config.ts")
    for cfg in [dash_vite, admin_vite]:
        assert "sourcemap: false" in cfg, "Production sourcemaps must be disabled"
        assert "manualChunks" in cfg, "Bundle chunk splitting must be configured"

    ci = read(".github/workflows/ci.yml")
    assert "validate_migrations.py" in ci and "npm audit" in ci and "flutter analyze" in ci
    print("PASS: Vite bundle optimization, sourcemap disabling, and CI/CD workflow verified.")

if __name__ == "__main__":
    print("Running Phase 8 Security & Hardening Verification Suite...")
    test_dispatch_notification_auth_hardening()
    test_migration_024_indexes_and_grants()
    test_vite_optimization_and_cicd()
    print("\n--- ALL PHASE 8 SECURITY CHECKS PASSED (3/3) ---")
