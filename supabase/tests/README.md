# Database Tests - QueueLess

This directory contains automated PostgreSQL test scripts for validating:
1. Multi-tenant RLS isolation between independent hospital tenants.
2. Concurrency-safe queue operations (`FOR UPDATE SKIP LOCKED`).
3. Prevention of duplicate active tickets for the same user in a queue.
4. Role restrictions for Owners, Managers, and Staff.

## Running Tests
Run pgTAP tests via Supabase CLI:
```bash
npx supabase test db
```
