# QueueLess Phase 7 — Setup & Execution Guide

## 1. Required Environment Variables (Names Only)
- **Business Dashboard (`dashboard/.env`)**:
  - `VITE_SUPABASE_URL`
  - `VITE_SUPABASE_ANON_KEY`
  - `VITE_ENABLE_DEMO_FALLBACK` (`false` in production)
- **Super Admin Dashboard (`admin-dashboard/.env`)**:
  - `VITE_SUPABASE_URL`
  - `VITE_SUPABASE_ANON_KEY`
- **Supabase Edge Functions (Secrets)**:
  - `SUPABASE_URL`
  - `SUPABASE_SERVICE_ROLE_KEY`
  - `FIREBASE_PROJECT_ID`
  - `FIREBASE_SERVICE_ACCOUNT`
- **Flutter Mobile (`mobile/`)**:
  - `SUPABASE_URL` & `SUPABASE_ANON_KEY` (via `--dart-define`)
  - `mobile/android/app/google-services.json`
  - `mobile/ios/Runner/GoogleService-Info.plist`

---

## 2. Exact Commands to Run the Platform
### Business Dashboard (`http://localhost:5173`)
```bash
cd dashboard
npm install
npm run dev
```

### Super Admin Control Center (`http://localhost:5174`)
```bash
cd admin-dashboard
npm install
npm run dev
```

### Flutter Customer Application
```bash
cd mobile
flutter pub get
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

### Supabase Migrations & Edge Functions
```bash
supabase db push
supabase functions deploy dispatch-notification
supabase functions deploy admin-provision
```

### Automated Verification Suites
```bash
python supabase/tests/validate_migrations.py
python supabase/tests/verify_phase7_e2e.py
python supabase/tests/verify_phase6.py
python supabase/tests/verify_phase5.py
python dashboard/tests/verify_phase4.py
python mobile/test/run_tests.py
```
