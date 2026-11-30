# Setup and Execution Guide - QueueLess

## 1. Prerequisites
- **Node.js**: v18+ (tested on Node v22.20.0)
- **npm** or **pnpm**
- **Flutter SDK**: 3.16+ (Dart 3.2+)
- **Git**
- **Supabase CLI** or hosted Supabase Project

## 2. Monorepo Structure
```
QueueLess/
├── mobile/            # Flutter customer application
├── dashboard/         # React business dashboard (Port 5173)
├── admin-dashboard/   # React platform admin portal (Port 5174)
├── supabase/          # Database migrations, RPCs, Edge Functions
├── docs/              # Specifications, Architecture, Database schema, API docs
└── DEVELOPMENT_STATUS.md
```

## 3. Quick Start

### 3.1 Backend (Supabase)
1. Initialize local Supabase instance:
   ```bash
   npx supabase start
   ```
2. Apply database migrations:
   ```bash
   npx supabase db reset
   ```

### 3.2 Business Dashboard
1. Navigate to dashboard:
   ```bash
   cd dashboard
   npm install
   npm run dev
   ```
2. Open `http://localhost:5173` in your browser.

### 3.3 Platform Admin Portal
1. Navigate to admin-dashboard:
   ```bash
   cd admin-dashboard
   npm install
   npm run dev
   ```
2. Open `http://localhost:5174` in your browser.

### 3.4 Customer Mobile App
1. Navigate to mobile:
   ```bash
   cd mobile
   flutter pub get
   flutter run
   ```
