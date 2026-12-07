# QueueLess Phase 9 — Flutter Mobile Release Guide

## 1. Current Mobile Release Status: **BLOCKED (Host Toolchain & Firebase Config Pending)**
- **Package ID**: `com.queueless.app` (`mobile/android/app/src/main/AndroidManifest.xml`)
- **Version**: `1.0.0+1` (`mobile/pubspec.yaml`)
- **Permissions Configured**: `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `INTERNET`, `ACCESS_NETWORK_STATE`, `POST_NOTIFICATIONS`, `VIBRATE`.
- **Missing Before Build**:
  - `mobile/android/app/google-services.json`
  - `mobile/ios/Runner/GoogleService-Info.plist` (and APNs `.p8` key in Firebase Console)
  - Android release keystore (`key.jks` + `android/key.properties`, never committed to Git)

## 2. Release Validation & Build Commands
Run on a workstation/CI runner with Flutter SDK installed:
```bash
cd mobile
flutter pub get
flutter analyze
flutter test
flutter build appbundle --release \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```
*(Do not publish to Google Play or App Store until Gate E, Gate F, and Stage 1–2 controlled rollout checks pass.)*
