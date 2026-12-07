# QueueLess Phase 9A — Gate F: Firebase & FCM Clearance

**Gate F Status:** **BLOCKED (Missing Real Firebase Config & Physical Device Tests)**

## 1. Existing Implementation Verified
- Flutter dependencies in `mobile/pubspec.yaml`: `firebase_core: ^3.1.0`, `firebase_messaging: ^15.0.1`, `flutter_local_notifications: ^17.1.2`.
- `mobile/lib/services/notification_service.dart`: Implements `firebaseMessagingBackgroundHandler`, `onMessage`, `onMessageOpenedApp`, `getInitialMessage`, `onTokenRefresh`, and Supabase RPCs (`register_device_token`, `remove_device_token`).
- `supabase/functions/dispatch-notification/index.ts`: Hardened HTTP v1 OAuth2 JWT + `UNREGISTERED` token cleanup.

## 2. Missing Human-Provisioned Assets
- `mobile/android/app/google-services.json` (**Missing**)
- `mobile/ios/Runner/GoogleService-Info.plist` (**Missing** — iOS release deferred if Android-first)
- Supabase Edge Function Secrets: `FIREBASE_PROJECT_ID`, `FIREBASE_SERVICE_ACCOUNT` (**Pending human configuration**)
- Physical Android device verification (foreground, background, terminated-state push receipt).
