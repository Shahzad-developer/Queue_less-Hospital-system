# QueueLess Phase 9A — Gate G: Privacy & Operational Policy Preparation

**Gate G Status:** **PREPARED FOR LEGAL / HUMAN REVIEW (Not Legally Approved)**

## 1. Data Inventory & Retention Schedule (Technical Preparation)
| Data Category | Tables / Storage | Purpose | Recommended Retention / Deletion |
|---|---|---|---|
| **Customer Profile** | `public.user_profiles` | Account identity & contact | Retained while active; deleted/anonymized upon user deletion request |
| **Queue Tickets & Events** | `queue_tickets`, `ticket_events` | Virtual queue operations & wait analytics | Operational retention window + anonymization policy per local health law |
| **Device Push Tokens** | `public.device_tokens` | FCM push delivery | Marked `is_active = false` on sign-out or `UNREGISTERED` response |
| **Hospital KYC Documents** | `hospital-verification-docs` (Private Bucket) | Hospital identity & license verification | Retained for compliance audit period; strictly restricted to authorized admins |
| **Audit Logs** | `public.audit_logs` | Immutable security & compliance trail | Append-only retention per security policy |

## 2. Required Human / Legal Deliverables
1. Published Privacy Policy & Terms of Service.
2. Customer Consent flow for push notifications and location services.
3. Hospital Data Controller / Processor Agreement.
4. Qualified legal assessment for launch jurisdictions (e.g., HIPAA / GDPR / local health data regulations).
