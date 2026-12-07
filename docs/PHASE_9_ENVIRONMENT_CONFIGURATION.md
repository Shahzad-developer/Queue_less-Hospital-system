# QueueLess Phase 9 — Environment Configuration

## 1. Environment Separation
Maintain 4 isolated environments:
1. **Local Development**: Local Vite dev servers (`5173`, `5174`), `VITE_ENABLE_DEMO_FALLBACK=true` optional for UI work, local or dev Supabase project.
2. **Testing**: Automated CI (`ubuntu-latest`) running Python validation suites, `npm audit`, Vite builds, and `flutter analyze && flutter test`.
3. **Staging**: Dedicated staging Supabase project (`staging` ref) for k6 load testing, migration dry-runs, and pilot verification.
4. **Production**: Linked production Supabase project (`liokymyjqyurwhxvheml`), `VITE_ENABLE_DEMO_FALLBACK=false`, rotated secrets, strict CORS/redirect URLs.

## 2. Environment Variables (Names Only — Never Commit Real Secrets)
- **`dashboard/.env.example`**: `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`, `VITE_ENABLE_DEMO_FALLBACK`
- **`admin-dashboard/.env.example`**: `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`
- **Supabase Edge Function Secrets**: `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, `FIREBASE_PROJECT_ID`, `FIREBASE_SERVICE_ACCOUNT`
- **Flutter `--dart-define`**: `SUPABASE_URL`, `SUPABASE_ANON_KEY` (plus `google-services.json` / `GoogleService-Info.plist`)
