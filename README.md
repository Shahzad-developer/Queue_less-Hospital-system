# QueueLess - Multi-Tenant Healthcare Queue Management Platform

QueueLess eliminates physical waiting in healthcare facilities by discovering genuine nearby hospitals via OpenStreetMap Overpass queries, allowing customers to join virtual queues, and enabling healthcare staff to call and manage queues in real time.

## Key Modules
1. **Customer Mobile Application**: Built with Flutter (Material 3, Riverpod, GoRouter, flutter_map) for iOS & Android. Real hospital discovery, distance calculation, virtual ticket tracking.
2. **Business Web Dashboard**: Built with React, TypeScript, Vite, Tailwind CSS, TanStack Query for hospital owners, managers, and counter staff.
3. **Platform Admin Portal**: Dedicated dashboard for SaaS operators to verify hospitals, manage subscriptions, and audit platform activities.
4. **Supabase PostgreSQL Backend**: Zero-trust multi-tenant database with strict Row Level Security (RLS), concurrency-safe atomic RPC functions, and Realtime event subscriptions.

## Getting Started
See [SETUP.md](file:///c:/Users/shahz/OneDrive/Desktop/MC%20Project/docs/SETUP.md) for complete instructions.
See [DEVELOPMENT_STATUS.md](file:///c:/Users/shahz/OneDrive/Desktop/MC%20Project/DEVELOPMENT_STATUS.md) for current implementation progress.
