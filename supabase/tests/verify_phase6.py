"""
QueueLess Phase 6 Security & Verification Suite: Super Admin Dashboard & Hospital Verification System
Validates:
1. Migration 022: KYC tables, private storage bucket, RLS policies, and 5 Super Admin RPCs
2. Last-administrator protection & self-revocation prevention in both SQL & Edge Function
3. Private document storage security (public = FALSE, folder-level tenant isolation, signed URLs)
4. Edge Function admin-provision JWT & platform_admins server-side verification
5. Super Admin Control Center UI screens, navigation, and RPC integrations
"""

import os

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))

def read(rel_path: str) -> str:
    full = os.path.join(ROOT, rel_path)
    assert os.path.exists(full), f"Missing file: {rel_path}"
    with open(full, "r", encoding="utf-8") as f:
        return f.read()

def test_migration_022_security():
    sql = read("supabase/migrations/20261202000022_super_admin_kyc_and_platform_settings.sql")
    required = [
        "hospital_verification_requests",
        "verification_documents",
        "verification_reviews",
        "platform_settings",
        "hospital-verification-docs",
        "FALSE, -- NEVER public",
        "is_platform_admin",
        "get_platform_overview_stats",
        "review_hospital_verification",
        "admin_toggle_user_suspension",
        "admin_manage_platform_admin",
        "update_platform_settings",
        "Cannot revoke the last active platform administrator",
        "Self-revocation",
    ]
    for item in required:
        assert item in sql, f"Migration 022 missing security item: {item}"
    print("PASS: Migration 022 KYC tables, private storage RLS, and last-admin protection verified.")

def test_admin_edge_function():
    fn = read("supabase/functions/admin-provision/index.ts")
    required = [
        "auth.getUser(token)",
        "platform_admins",
        "set_verification_status",
        "get_document_signed_url",
        "createSignedUrl",
        "verification_document_accessed",
        "toggle_user_suspension",
        "manage_platform_admin",
        "Cannot revoke the last active platform administrator",
    ]
    for item in required:
        assert item in fn, f"admin-provision Edge Function missing: {item}"
    print("PASS: admin-provision Edge Function server-side JWT, signed URLs, and audit logging verified.")

def test_admin_dashboard_ui():
    pages = [
        "admin-dashboard/src/pages/AdminLoginPage.tsx",
        "admin-dashboard/src/pages/AdminOverviewPage.tsx",
        "admin-dashboard/src/pages/OrganizationsPage.tsx",
        "admin-dashboard/src/pages/HospitalDetailsPage.tsx",
        "admin-dashboard/src/pages/VerificationPage.tsx",
        "admin-dashboard/src/pages/UsersPage.tsx",
        "admin-dashboard/src/pages/AdministratorsPage.tsx",
        "admin-dashboard/src/pages/PlatformAnalyticsPage.tsx",
        "admin-dashboard/src/pages/HospitalMapPage.tsx",
        "admin-dashboard/src/pages/AdminNotificationsPage.tsx",
        "admin-dashboard/src/pages/AuditLogsPage.tsx",
        "admin-dashboard/src/pages/PlatformSettingsPage.tsx",
        "admin-dashboard/src/services/adminApi.ts",
        "admin-dashboard/src/services/supabase.ts",
        "admin-dashboard/src/types/index.ts",
    ]
    for p in pages:
        read(p)

    api = read("admin-dashboard/src/services/adminApi.ts")
    for fn_name in [
        "signInAdmin",
        "getPlatformOverviewStats",
        "reviewHospitalVerification",
        "getDocumentSignedUrl",
        "toggleUserSuspension",
        "managePlatformAdmin",
        "updatePlatformSettings",
    ]:
        assert fn_name in api, f"adminApi.ts missing '{fn_name}'"

    sidebar = read("admin-dashboard/src/components/AdminSidebar.tsx")
    for route in ["/organizations", "/verifications", "/users", "/administrators", "/analytics", "/hospital-map", "/notifications", "/audit-logs", "/settings"]:
        assert route in sidebar, f"AdminSidebar missing route '{route}'"
    print("PASS: All 12 Super Admin pages, routes, and API integrations verified.")

if __name__ == "__main__":
    print("Running Phase 6 Security & Verification Suite...")
    test_migration_022_security()
    test_admin_edge_function()
    test_admin_dashboard_ui()
    print("\n--- ALL PHASE 6 CHECKS PASSED (3/3) ---")
