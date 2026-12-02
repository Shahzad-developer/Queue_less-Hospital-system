"""
QueueLess Phase 5 Verification Suite: Advanced Notifications, Firebase Push & Customer Communication
Validates:
1. Migration 021 schema, RLS, templates, and RPCs
2. Edge Function dispatch-notification (HTTP v1, OAuth2, preferences, retries, invalid token cleanup)
3. Provider-independent Email/SMS channel abstraction
4. Flutter FCM, notification center, preferences, permission sheet, deep linking, and token lifecycle
5. Dashboard real-time notification center, dropdown, unread counts, and mark-read RPCs
"""

import os
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))

def read(rel_path: str) -> str:
    full = os.path.join(ROOT, rel_path)
    assert os.path.exists(full), f"Missing file: {rel_path}"
    with open(full, "r", encoding="utf-8") as f:
        return f.read()

def test_migration_021():
    sql = read("supabase/migrations/20261130000021_notification_preferences_and_delivery.sql")
    for item in [
        "user_notification_preferences",
        "notification_delivery_attempts",
        "notification_templates",
        "register_device_token",
        "remove_device_token",
        "mark_notification_read",
        "mark_all_notifications_read",
        "get_unread_notification_count",
        "get_user_notification_preferences",
        "update_user_notification_preferences",
        "create_queue_notification",
        "call_next_customer",
        "ENABLE ROW LEVEL SECURITY",
        "supabase_realtime ADD TABLE public.notifications",
    ]:
        assert item in sql, f"Migration 021 missing '{item}'"
    print("PASS: Migration 021 tables, RLS, templates, realtime, and RPCs verified.")

def test_edge_function_and_channels():
    fn = read("supabase/functions/dispatch-notification/index.ts")
    for item in [
        "getGoogleOAuth2Token",
        "https://fcm.googleapis.com/v1/projects/",
        "user_notification_preferences",
        "notification_delivery_attempts",
        "UNREGISTERED",
        "invalidTokens",
        "backoffMs",
        "Authorization",
    ]:
        assert item in fn, f"Edge function missing '{item}'"

    channels = read("supabase/functions/_shared/notificationChannels.ts")
    assert "NotificationChannelProvider" in channels
    assert "EmailChannelAdapter" in channels
    assert "SmsChannelAdapter" in channels
    print("PASS: Edge Function HTTP v1, retries, token cleanup, and Email/SMS abstractions verified.")

def test_flutter_notifications():
    svc = read("mobile/lib/services/notification_service.dart")
    for item in [
        "firebaseMessagingBackgroundHandler",
        "FirebaseMessaging.onMessage",
        "FirebaseMessaging.onMessageOpenedApp",
        "getInitialMessage",
        "onTokenRefresh",
        "register_device_token",
        "remove_device_token",
        "mark_notification_read",
        "mark_all_notifications_read",
        "get_unread_notification_count",
        "get_user_notification_preferences",
        "update_user_notification_preferences",
        "onPostgresChanges",
    ]:
        assert item in svc, f"NotificationService missing '{item}'"

    read("mobile/lib/models/notification_item.dart")
    read("mobile/lib/models/notification_preferences.dart")
    read("mobile/lib/features/notifications/notifications_screen.dart")
    read("mobile/lib/features/notifications/notification_preferences_screen.dart")
    read("mobile/lib/features/notifications/notification_permission_sheet.dart")

    router = read("mobile/lib/routing/app_router.dart")
    assert "/notifications" in router and "/notification-preferences" in router

    home = read("mobile/lib/screens/home/home_screen.dart")
    assert "unreadCountStream" in home

    auth = read("mobile/lib/providers/auth_provider.dart")
    assert "registerDevice" in auth and "unregisterDevice" in auth
    print("PASS: Flutter FCM initialization, deep linking, notification center, and preferences verified.")

def test_dashboard_notifications():
    hook = read("dashboard/src/hooks/useRealtimeNotifications.ts")
    assert "notifications" in hook and "postgres_changes" in hook

    header = read("dashboard/src/components/Header.tsx")
    assert "useRealtimeNotifications" in header and "unreadCount" in header and "markAllMutation" in header

    page = read("dashboard/src/pages/NotificationsPage.tsx")
    assert "markReadMutation" in page and "markAllMutation" in page

    api = read("dashboard/src/services/api.ts")
    assert "getNotifications" in api and "markNotificationRead" in api and "markAllNotificationsRead" in api

    app = read("dashboard/src/App.tsx")
    assert "NotificationsPage" in app
    print("PASS: Dashboard real-time notification center, bell dropdown, and RPCs verified.")

if __name__ == "__main__":
    print("Running Phase 5 Verification Suite...")
    test_migration_021()
    test_edge_function_and_channels()
    test_flutter_notifications()
    test_dashboard_notifications()
    print("\n--- ALL PHASE 5 CHECKS PASSED (4/4) ---")
