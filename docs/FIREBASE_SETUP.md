# Firebase Cloud Messaging (FCM) Setup Guide for QueueLess

## 1. Firebase Project Configuration
1. Create or select a Firebase project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Cloud Messaging API (V1)** in Google Cloud Console for the project.

---

## 2. Android Setup (`mobile/android/`)
1. Register an Android app in Firebase using package name: `com.queueless.app` (matches `mobile/android/app/src/main/AndroidManifest.xml`).
2. Download `google-services.json` and place it at:
   `mobile/android/app/google-services.json`
3. `AndroidManifest.xml` already declares the required permissions:
   - `android.permission.INTERNET`
   - `android.permission.POST_NOTIFICATIONS` (Android 13+)
   - `android.permission.VIBRATE`
4. High-priority Android notification channel `queueless_queue_alerts` is automatically created at runtime by `NotificationService`.

---

## 3. iOS Setup (`mobile/ios/`)
1. Register an iOS app in Firebase using your Xcode Bundle Identifier.
2. Download `GoogleService-Info.plist` and place it in `mobile/ios/Runner/GoogleService-Info.plist`.
3. In Xcode, enable **Push Notifications** and **Background Modes -> Remote notifications** capabilities.
4. Upload your Apple Push Notification service (APNs) Auth Key (`.p8`) to **Firebase Console -> Project Settings -> Cloud Messaging -> Apple app configuration**.

---

## 4. Supabase Edge Function Secrets
Never expose Firebase service account credentials in Flutter or React clients. Configure them strictly as Supabase Edge Function Secrets:

```bash
supabase secrets set FIREBASE_PROJECT_ID="your-firebase-project-id"
supabase secrets set FIREBASE_SERVICE_ACCOUNT='{"type":"service_account","project_id":"...","private_key":"-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n","client_email":"..."}'
```

Deploy the Edge Function:
```bash
supabase functions deploy dispatch-notification
```

---

## 5. Token Lifecycle
- **Registration**: On login or permission grant, `NotificationService.registerDevice()` retrieves the FCM token and calls `register_device_token(p_device_token, p_platform)`.
- **Refresh**: `FirebaseMessaging.onTokenRefresh` automatically re-syncs rotated tokens.
- **Sign-Out**: `AuthStateNotifier.signOut()` calls `NotificationService.unregisterDevice()` -> `remove_device_token`, marking the device inactive.
- **Invalid Token Cleanup**: `dispatch-notification` automatically deactivates tokens when FCM returns `UNREGISTERED` or `NotRegistered`.
