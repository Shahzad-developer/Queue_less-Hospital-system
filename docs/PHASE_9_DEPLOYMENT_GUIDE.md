# QueueLess Phase 9 — Deployment & DNS Guide

## 1. Prerequisites (Must Pass Before Running Deployment)
- Rotate exposed `sb_secret_...` key in Supabase Dashboard -> Project Settings -> API Keys.
- Clear or formally accept Gate D npm advisories, and pass Gate E (Flutter) & Gate F (Firebase/FCM).

## 2. Backend Deployment Commands (Run After Authorization)
```powershell
npx supabase db push --linked
npx supabase functions deploy dispatch-notification
npx supabase functions deploy admin-provision
```

## 3. Web Dashboard Hosting & Domain Configuration
Deploy `dashboard/dist` and `admin-dashboard/dist` as separate static sites (e.g., Cloudflare Pages / Vercel / Netlify):
- **Hospital Dashboard**: `hospital.<YOUR_DOMAIN>` (or provider-assigned `*.pages.dev` / `*.vercel.app` URL until domain is supplied).
- **Super Admin Dashboard**: `admin.<YOUR_DOMAIN>` (keep on a separate origin from the hospital dashboard).
- **DNS Records (when custom domain is supplied)**:
  - `CNAME` `hospital` -> hosting provider target (HTTPS forced, HSTS enabled)
  - `CNAME` `admin` -> hosting provider target (HTTPS forced, HSTS enabled)
  - `TXT` -> domain ownership & SPF/DKIM verification records
- **Supabase Auth Allowed Redirect URLs**: Add both production HTTPS origins in Supabase Dashboard -> Authentication -> URL Configuration.
