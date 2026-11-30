# QueueLess Supabase Setup & Local Development Guide

## 1. Prerequisites
- Docker Desktop (running)
- Node.js v18+
- Supabase CLI (`npx supabase` or installed globally)

## 2. Local Environment Initialization
1. From the repository root, start Supabase:
   ```bash
   npx supabase start
   ```
2. Supabase will output:
   - API URL: `http://localhost:54321`
   - DB URL: `postgresql://postgres:postgres@localhost:54322/postgres`
   - Studio URL: `http://localhost:54323`
   - Inbucket (Email test): `http://localhost:54324`
   - Anon Key: `<local-anon-key>`
   - Service Role Key: `<local-service-role-key>`

## 3. Database Migrations Workflow
- Migrations are stored in `supabase/migrations/` with ISO timestamps (e.g. `20261130000001_initial_schema.sql`).
- Apply migrations:
  ```bash
  npx supabase db reset
  ```
- Create a new migration:
  ```bash
  npx supabase migration new <migration_name>
  ```

## 4. Edge Functions Workflow
- Edge Functions are located in `supabase/functions/`.
- Test Edge Functions locally:
  ```bash
  npx supabase functions serve --env-file ./supabase/.env.local
  ```

## 5. Security Principles
- All tables in `public` must enable Row Level Security (`ALTER TABLE ... ENABLE ROW LEVEL SECURITY`).
- All state updates to queues and tickets MUST use verified PostgreSQL RPC functions with `SECURITY DEFINER` and a fixed `search_path = public, extensions`.
- Service-role key must NEVER be included in frontend code.
