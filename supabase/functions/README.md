# Supabase Edge Functions - QueueLess

Edge Functions run on the Deno runtime and provide secure server-side logic for actions requiring elevated privileges, such as dispatching FCM push notifications and verifying webhooks.

## Directory Structure
```
functions/
├── dispatch-notification/   # Dispatches push notifications to FCM for ticket state changes
└── _shared/                 # Shared utilities, Supabase client, CORS headers
```

## Local Development
Run functions locally:
```bash
npx supabase functions serve
```
Deploy function:
```bash
npx supabase functions deploy <function-name>
```
