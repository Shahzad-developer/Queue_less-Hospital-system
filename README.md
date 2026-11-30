# QueueLess - Multi-Tenant Healthcare Queue Management Platform

QueueLess eliminates physical waiting in healthcare facilities by discovering genuine nearby hospitals via OpenStreetMap Overpass queries, allowing customers to join virtual queues, and enabling healthcare staff to call and manage queues in real time.

## System Components
1. **Customer Mobile Application (`mobile/`)**:
   - Framework: Flutter / Dart (Material 3).
   - State & Navigation: Riverpod + GoRouter.
   - Core Architecture: Layered architecture (`core`, `models`, `services`, `repositories`, `providers`, `routing`, `screens`, `widgets`).
   - Permissions Configured: Android (`ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `POST_NOTIFICATIONS`) and iOS (`NSLocationWhenInUseUsageDescription`).
   - Screens implemented: Splash, Welcome, Login, Register, Home, Profile, Settings.
2. **Business Web Dashboard (`dashboard/`)**:
   - Framework: React 18, TypeScript, Vite, Tailwind CSS.
   - Routing & State: React Router v6, TanStack Query v5.
   - Layout: Responsive sidebar navigation, notification header, modular KPI cards.
   - Pages implemented: Login, Overview, Queue Operations, Departments, Services, Counters, Staff, Analytics, Settings.
   - Verified: Production build passes cleanly (`dist/` generated).
3. **Platform Admin Portal (`admin-dashboard/`)**:
   - Framework: React 18, TypeScript, Vite, Tailwind CSS.
   - Access: Dedicated privileged tenant portal for SaaS administrators.
   - Pages implemented: Admin Login, System Overview, Organizations, Hospital Verification & KYC, Platform Users, SaaS Analytics, Audit Logs, Settings.
   - Verified: Production build passes cleanly (`dist/` generated).
4. **Supabase PostgreSQL Backend (`supabase/`)**:
   - Architecture: PostgreSQL with Row Level Security (RLS) and multi-tenant isolation.
   - Concurrency & Queue Engine: Transaction-safe RPC functions with `SECURITY DEFINER` and `SELECT ... FOR UPDATE SKIP LOCKED`.
   - Local Configuration: Multi-port service definitions in `supabase/config.toml`.

## Getting Started
See [SETUP.md](file:///c:/Users/shahz/OneDrive/Desktop/MC%20Project/docs/SETUP.md) for full instructions.
See [DEVELOPMENT_STATUS.md](file:///c:/Users/shahz/OneDrive/Desktop/MC%20Project/DEVELOPMENT_STATUS.md) for current implementation progress and verification logs.
