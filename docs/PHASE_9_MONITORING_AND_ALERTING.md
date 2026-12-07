# QueueLess Phase 9 — Monitoring & Alerting Plan

## 1. Current Monitoring Status: **Prepared (Not Yet Active)**
No external APM/uptime alerts are active yet. Configure the following before Stage 2 (Pilot Hospital):

| Layer | Signals to Monitor | Source / Tool |
|---|---|---|
| **Supabase Database** | Connection pool usage, slow queries, 5xx API errors, RLS denials | Supabase Dashboard -> Reports & Logs |
| **Edge Functions** | `dispatch-notification` & `admin-provision` error rates, latency | Supabase Edge Function Logs |
| **Queue Integrity** | Duplicate ticket attempts, failed RPC calls, unexpected queue delays | `public.ticket_events` & `public.audit_logs` |
| **Notifications** | `notification_delivery_attempts` (`failed`, `invalid_token`), retry exhaustion | `public.notification_delivery_attempts` |
| **Web Dashboards** | Uptime & HTTP 200 checks on Hospital & Admin URLs | External uptime monitor (e.g. BetterStack / UptimeRobot) |
| **Mobile App** | Crash-free sessions & fatal exceptions | Firebase Crashlytics (optional addition post-FCM setup) |
