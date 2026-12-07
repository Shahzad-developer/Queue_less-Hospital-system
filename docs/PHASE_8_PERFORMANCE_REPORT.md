# QueueLess Phase 8 — Performance Report

## 1. Web Dashboards Bundle Optimization (Measured)
Added `build.sourcemap: false` and `manualChunks` in `dashboard/vite.config.ts` and `admin-dashboard/vite.config.ts`:
- **Business Dashboard (`dashboard/`)**:
  - App entry chunk reduced from **`976.93 kB`** (`265.95 kB` gzip) down to **`113.17 kB`** (`25.59 kB` gzip).
  - Vendor chunks split into `react-vendor` (`163.90 kB`), `supabase-vendor` (`272.86 kB`), and `charts-vendor` (`425.13 kB`) — eliminating all Vite >500 kB warnings.
- **Super Admin Dashboard (`admin-dashboard/`)**:
  - Split into app chunk + `react-vendor` + `supabase-vendor` with `sourcemap: false`.

## 2. Flutter & Realtime Performance
- Supabase Realtime subscriptions in `useRealtimeQueue.ts` and `useRealtimeNotifications.ts` are scoped by `business_id` filter and cleanly call `supabase.removeChannel(channel)` on unmount.
- Flutter `NotificationService` unsubscribes streams in `dispose()` and closes Realtime channels on sign-out.
- Live Flutter frame-timing / memory profiling is blocked locally due to missing Flutter SDK on host `PATH`.
