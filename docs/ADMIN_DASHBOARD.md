# QueueLess Super Admin Control Center (`admin-dashboard/`)

The QueueLess Super Admin Control Center is a dedicated platform-level administration portal strictly isolated from individual hospital dashboards.

---

## 1. Security & Authentication Model
- **No Public Registration**: Administrator accounts cannot be created via public sign-up.
- **Server-Side Verification**: Every login, RPC (`get_platform_overview_stats`, `review_hospital_verification`, `admin_toggle_user_suspension`, `admin_manage_platform_admin`, `update_platform_settings`), and Edge Function (`admin-provision`) verifies active membership in `public.platform_admins` (`is_active = TRUE`).
- **Last-Administrator Guard**: Both PostgreSQL and `admin-provision` block self-revocation and prevent revoking the last active platform administrator.

---

## 2. Control Center Modules (10 Routes)
1. **Overview (`/`)**: Live platform KPIs (Total/Verified/Pending/Rejected/Suspended Hospitals, Customers, Owners, Staff, Tickets Today, Active Queues) with date range filters (`7d`, `30d`, `90d`) and recent audit activity.
2. **Hospitals (`/organizations` & `/organizations/:id`)**: Searchable/filterable hospital directory with detailed profile pages showing departments, services, counters, queues, staff, and ticket counts.
3. **Verification Requests (`/verifications`)**: KYC review workspace with configurable 6-point checklist, private signed-URL document viewer, and transactional Approve/Reject/Under-Review/Suspend/Restore controls.
4. **Users (`/users`)**: Platform-wide user directory with non-destructive account suspension and restoration.
5. **Administrators (`/administrators`)**: Provision or revoke SuperAdmin privileges with explicit confirmation and last-admin protection.
6. **Analytics (`/analytics`)**: Real-time verification rates, ticket completion rates, and country distribution computed directly from PostgreSQL.
7. **Hospital Map (`/hospital-map`)**: Geographic coordinate distribution strictly separating Registered Hospitals, Verified Hospitals, and External OSM Discovery.
8. **Notifications (`/notifications`)**: Real-time platform notification center via Supabase Realtime.
9. **Audit Logs (`/audit-logs`)**: Immutable security log of all administrative actions and document accesses.
10. **Platform Settings (`/settings`)**: Global maintenance mode, registration gates, and contact configuration.
