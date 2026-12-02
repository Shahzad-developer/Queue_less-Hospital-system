# QueueLess Phase 7 — API & RPC Integration Reference

## 1. Customer Mobile (`mobile/lib/services/supabase_service.dart` & `notification_service.dart`)
| RPC / Table | Parameters / Filter | Authorization |
|---|---|---|
| `businesses` (SELECT) | `is_active = true`, `verification_status = 'verified'`, `business_type = 'hospital'` | Public read for verified active hospitals |
| `join_queue` | `p_queue_id`, `p_idempotency_key` | Authenticated customer |
| `get_ticket_status` | `p_ticket_id` | Ticket owner or hospital staff |
| `cancel_ticket` | `p_ticket_id`, `p_reason` | Ticket owner or hospital staff |
| `register_device_token` | `p_device_token`, `p_platform` | Authenticated user |
| `remove_device_token` | `p_device_token` | Authenticated user |
| `mark_notification_read` / `mark_all_notifications_read` | `p_notification_id` / none | Notification owner (`auth.uid()`) |
| `get_user_notification_preferences` / `update_user_notification_preferences` | Preference flags | Authenticated user |

---

## 2. Hospital Business Dashboard (`dashboard/src/services/api.ts`)
| RPC | Parameters | Required Role |
|---|---|---|
| `call_next_customer` | `p_business_id`, `p_counter_id`, `p_queue_id` | `staff`+ (`FOR UPDATE SKIP LOCKED`) |
| `start_serving` | `p_ticket_id` | `staff`+ |
| `complete_ticket` | `p_ticket_id`, `p_notes` | `staff`+ |
| `skip_ticket` / `mark_no_show` / `cancel_ticket` | `p_ticket_id`, `p_reason` | `staff`+ |
| `get_queue_statistics` | `p_business_id` | `staff`+ |
| `get_hospital_analytics_breakdown` | `p_business_id`, `p_days` | `manager`+ |
| `create_department` / `create_service` / `create_counter` / `create_queue` / `invite_business_member` | Entity fields | `manager`+ |

---

## 3. Super Admin Control Center (`admin-dashboard/src/services/adminApi.ts`)
| RPC / Edge Function | Parameters | Required Role |
|---|---|---|
| `get_platform_overview_stats` | `p_start_date`, `p_end_date` | `is_platform_admin(auth.uid())` |
| `review_hospital_verification` | `p_business_id`, `p_new_status`, `p_notes`, `p_checklist` | `is_platform_admin(auth.uid())` |
| `admin_toggle_user_suspension` | `p_target_user_id`, `p_suspend`, `p_reason` | `is_platform_admin(auth.uid())` |
| `admin_manage_platform_admin` | `p_target_user_id`, `p_grant` | `is_platform_admin(auth.uid())` (Last-admin guard) |
| `update_platform_settings` | `p_settings` | `is_platform_admin(auth.uid())` |
| `admin-provision` (`get_document_signed_url`) | `document_id` | Bearer JWT + `platform_admins` |
