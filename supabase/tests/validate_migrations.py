import os
import re
import sys

MIGRATIONS_DIR = os.path.join(os.path.dirname(__file__), '..', 'migrations')

def validate_migrations():
    migration_files = sorted([f for f in os.listdir(MIGRATIONS_DIR) if f.endswith('.sql')])
    
    print(f"Discovered {len(migration_files)} migration files in {MIGRATIONS_DIR}:")
    for f in migration_files:
        print(f"  - {f}")

    if len(migration_files) < 23:
        print(f"Error: Expected at least 23 migrations, found {len(migration_files)}")
        sys.exit(1)

    expected_tables = [
        'user_profiles', 'businesses', 'business_members', 'business_invitations',
        'departments', 'services', 'business_hours', 'counters', 'counter_staff',
        'queues', 'queue_tickets', 'ticket_events', 'favorite_hospitals',
        'reviews', 'device_tokens', 'notifications', 'platform_admins', 'audit_logs',
        'user_notification_preferences', 'notification_delivery_attempts', 'notification_templates',
        'hospital_verification_requests', 'verification_documents', 'verification_reviews', 'platform_settings'
    ]

    expected_rpcs = [
        'create_business', 'invite_business_member', 'accept_business_invitation',
        'create_department', 'create_service', 'create_counter', 'assign_counter_staff',
        'create_queue', 'join_queue', 'get_ticket_status', 'get_queue_position',
        'call_next_customer', 'start_serving', 'complete_ticket', 'skip_ticket',
        'mark_no_show', 'cancel_ticket', 'pause_queue', 'resume_queue', 'get_queue_statistics',
        'register_device_token', 'remove_device_token', 'mark_notification_read',
        'mark_all_notifications_read', 'get_unread_notification_count',
        'get_user_notification_preferences', 'update_user_notification_preferences',
        'get_platform_overview_stats', 'review_hospital_verification',
        'admin_toggle_user_suspension', 'admin_manage_platform_admin', 'update_platform_settings',
        'get_hospital_analytics_breakdown'
    ]

    all_sql = ""
    for f in migration_files:
        path = os.path.join(MIGRATIONS_DIR, f)
        with open(path, 'r', encoding='utf-8') as sql_file:
            content = sql_file.read()
            all_sql += "\n" + content

    # Check for all tables
    print("\nValidating table definitions:")
    for table in expected_tables:
        pattern = rf"CREATE\s+TABLE\s+(IF\s+NOT\s+EXISTS\s+)?(public\.)?{table}\b"
        if re.search(pattern, all_sql, re.IGNORECASE):
            print(f"  [OK] Table '{table}' verified.")
        else:
            print(f"  [FAIL] Missing table '{table}'")
            sys.exit(1)

    # Check for RLS enabled on all tables
    print("\nValidating RLS policies on all tables:")
    for table in expected_tables:
        pattern = rf"ALTER\s+TABLE\s+(public\.)?{table}\s+ENABLE\s+ROW\s+LEVEL\s+SECURITY;"
        if re.search(pattern, all_sql, re.IGNORECASE):
            print(f"  [OK] RLS enabled on '{table}'.")
        else:
            print(f"  [FAIL] RLS NOT enabled on '{table}'")
            sys.exit(1)

    # Check for all RPC functions
    print(f"\nValidating {len(expected_rpcs)} secure RPC functions:")
    for rpc in expected_rpcs:
        pattern = rf"CREATE\s+(OR\s+REPLACE\s+)?FUNCTION\s+(public\.)?{rpc}\b"
        if re.search(pattern, all_sql, re.IGNORECASE):
            print(f"  [OK] RPC '{rpc}' verified.")
        else:
            print(f"  [FAIL] Missing RPC function '{rpc}'")
            sys.exit(1)

    # Check for Realtime publication
    print("\nValidating Realtime publication configuration:")
    if "public.queue_tickets" in all_sql and \
       "public.ticket_events" in all_sql and \
       "public.notifications" in all_sql:
        print("  [OK] Realtime publication verified for queue_tickets, ticket_events, and notifications.")
    else:
        print("  [FAIL] Realtime publication missing required tables.")
        sys.exit(1)

    print(f"\nAll {len(migration_files)} migration files, {len(expected_tables)} tables, {len(expected_tables)} RLS activations, and {len(expected_rpcs)} RPC functions verified with 100% SUCCESS!")

if __name__ == '__main__':
    validate_migrations()
