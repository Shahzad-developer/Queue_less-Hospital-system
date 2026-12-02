# QueueLess Notification & Communication Architecture

## 1. Overview
QueueLess implements a multi-channel, event-driven notification system connecting PostgreSQL transactional RPCs, Supabase Realtime, Supabase Edge Functions, Firebase Cloud Messaging (FCM HTTP v1), the Flutter Customer Application, and the React Hospital Management Dashboard.

---

## 2. End-to-End Event Flow
```
Queue Event (e.g., call_next_customer RPC)
  │
  ▼
PostgreSQL SECURITY DEFINER Validation
  ├── Evaluates user_notification_preferences (opt-outs)
  ├── Inserts record into public.notifications
  └── Inserts initial attempt into notification_delivery_attempts ('queued')
  │
  ├─────────────────────────┐
  ▼                         ▼
Supabase Realtime        Supabase Edge Function (dispatch-notification)
(Postgres Changes)         ├── Authenticates via Service Role
  │                        ├── Re-validates user preferences
  ▼                        ├── Generates Google OAuth2 JWT (RS256)
In-App Notification        ├── Sends to FCM HTTP v1 (or Legacy fallback)
Center & Unread Badge      ├── Retries transient 429/5xx with exponential backoff
(Flutter & Dashboard)      ├── Deactivates UNREGISTERED / invalid tokens
                           └── Updates delivery_status & delivery_attempts
```

---

## 3. Notification Events Supported

### Queue Events
- `ticket_created` — Ticket confirmed with initial queue position
- `turn_approaching` — Customer is next in line
- `ticket_called` — Urgent alert with counter assignment (`It's Your Turn!`)
- `service_started` — Consultation commenced at assigned counter
- `service_completed` — Visit completed
- `queue_delayed` — Significant waiting-time update
- `queue_paused` / `queue_resumed` / `queue_closed` — Operational queue state changes
- `ticket_cancelled` / `ticket_noshow` — Finalized ticket outcomes

### Account & Hospital Events
- `announcement` — Hospital-wide operational advisories
- `security_alert` — Important account security alerts

---

## 4. Delivery Reliability & Status Lifecycle
Every notification tracks distinct delivery states:
1. `pending` / `queued`: Created in database and queued for dispatch.
2. `sent_to_fcm`: Accepted by Firebase Cloud Messaging HTTP v1 API.
3. `delivered`: Confirmed or in-app history recorded when push is muted.
4. `failed`: Exhausted exponential-backoff retries (up to 3 attempts).
5. `invalid_token`: Token rejected by FCM (`UNREGISTERED` / `NotRegistered`), automatically marking `device_tokens.is_active = false`.

---

## 5. Email & SMS Channel Abstraction
Provider-independent interfaces are prepared in `supabase/functions/_shared/notificationChannels.ts`:
- `NotificationChannelProvider`
- `EmailChannelAdapter` (`EMAIL_PROVIDER_API_KEY`)
- `SmsChannelAdapter` (`SMS_PROVIDER_API_KEY`)

No external paid providers are coupled directly into core queue logic.
