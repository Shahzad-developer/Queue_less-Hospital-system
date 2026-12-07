# QueueLess Phase 9 — Production Architecture

```
                        +-----------------------------+
                        |   OpenStreetMap / Overpass  |
                        |  (External Discovery Only)  |
                        +--------------+--------------+
                                       | HTTPS (Read-Only)
                                       v
+------------------+    HTTPS    +-----+------+    HTTPS/WSS   +-------------------------+
| Flutter Mobile   +<----------->+  Supabase  +<-------------->+ Hospital Web Dashboard  |
| (Android / iOS)  |             |  Platform  |                | (Vite SPA, Port 5173)   |
+--------+---------+             |            |                +-------------------------+
         ^                       | PostgreSQL |
         | FCM HTTP v1           | 24 Migr.   |    HTTPS/WSS   +-------------------------+
         |                       | RLS + RPCs +<-------------->+ Super Admin Control Ctr |
+--------+---------+             | Realtime   |                | (Vite SPA, Port 5174)   |
| Firebase Cloud   +<------------+ Edge Funcs |                +-------------------------+
| Messaging (FCM)  |  OAuth2 JWT | Storage    |
+------------------+             +------------+
```

## Component Boundaries
- **Customer Mobile App**: Connects to Supabase via `anon` / publishable key only. Queries Overpass API directly for external hospital discovery (never merged with verified QueueLess businesses).
- **Hospital Dashboard & Super Admin Dashboard**: Hosted as separate static SPAs behind HTTPS (e.g. `hospital.<domain>` and `admin.<domain>`, or hosting-provider URLs until custom domains are supplied). Sourcemaps disabled (`sourcemap: false`).
- **Supabase Backend**: Enforces multi-tenant isolation via PostgreSQL RLS on all 25 tables, `SECURITY DEFINER` RPCs with `SET search_path`, private `hospital-verification-docs` bucket, and Deno Edge Functions (`dispatch-notification`, `admin-provision`).
