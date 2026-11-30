# QueueLess - Multi-Tenant Healthcare Queue Management Platform

QueueLess eliminates physical waiting in healthcare facilities by discovering genuine nearby hospitals via OpenStreetMap Overpass queries, allowing customers to join virtual queues, and enabling healthcare staff to call and manage queues in real time.

## System Components
1. **Customer Mobile Application (`mobile/`)**:
   - **Framework**: Flutter / Dart (Material 3).
   - **State Management & Routing**: Riverpod (`StateNotifierProvider`, `FutureProvider`) + GoRouter (`AppRouter` with 21 distinct routes).
   - **Live Hospital Discovery**: OpenStreetMap Overpass API (`amenity=hospital`, `healthcare=hospital`) with strict filtering against pharmacies, clinics, laboratories, and private practices.
   - **Location**: Geodesic distance calculation (Haversine formula), GPS runtime permissions, manual location selector, and radius filtering (5 km, 10 km, 25 km, 50 km).
   - **Interactive Map**: `flutter_map` with OpenStreetMap raster tiles, user position marker, hospital markers, and map preview cards.
   - **Virtual Queue Engine**: Connected to Supabase PostgreSQL backend. Enables authenticated patients to select departments, services, view wait times, join queues with atomic ticket generation (`join_queue` RPC), monitor live ticket position, and cancel tickets (`cancel_ticket` RPC).
   - **Customer Features**: Search by name, favorite hospitals persistence, ticket history, push notification device token registration.
2. **Business Web Dashboard (`dashboard/`)**:
   - React 18, TypeScript, Vite, Tailwind CSS, TanStack Query.
   - Counter operations, queue calls, staff management, and analytics. Verified production build.
3. **Platform Admin Portal (`admin-dashboard/`)**:
   - React 18, TypeScript, Vite, Tailwind CSS, TanStack Query.
   - Super-administrator portal for hospital KYC verification, tenant management, and audit logs.
4. **Supabase PostgreSQL Backend (`supabase/`)**:
   - 20 ordered migrations, 18 tables, strict multi-tenant Row Level Security (RLS), 20 secure transactional RPC functions with row locks, and Realtime publications.

## Getting Started
See [SETUP.md](file:///c:/Users/shahz/OneDrive/Desktop/MC%20Project/docs/SETUP.md) for full instructions.
See [DEVELOPMENT_STATUS.md](file:///c:/Users/shahz/OneDrive/Desktop/MC%20Project/DEVELOPMENT_STATUS.md) for phase tracking and verification logs.
