# Pet AI Mobile (`dog_ai_app`)

Flutter mobile app for AI-powered pet support, including authentication, chat streaming, pet profile management, notifications, and subscription flows.

## Tech Stack

- Flutter + Dart (SDK constraint: `^3.9.0`)
- State management: GetX + Riverpod
- Networking: Dio
- Storage: `flutter_secure_storage`, `get_storage`, `shared_preferences`
- Notifications: Firebase Messaging + local notifications
- In-app purchases: `purchases_flutter`
- Localization: English + German

## Project Structure

Top-level folders:

- `lib/` - application source code
- `assets/` - images and svg assets
- `android/` - Android platform configuration
- `ios/` - iOS platform configuration
- `test/` - tests

Main app structure in `lib/`:

- `lib/main.dart` - app entry point and dependency initialization
- `lib/modules/` - feature modules grouped by domain
  - `auth/` - onboarding, login/signup, OTP, user setup
  - `chat/` - AI chat UI, controllers, repository, stream parsing
  - `pet_profile/` - pet info, contexts, profile and related flows
  - `subscription/` - subscription and premium-related screens/repositories
  - `notifications/` - notification controllers/repository
  - `profile/` - user profile views
- `lib/services/` - shared services (API, storage, notifications, uploads)
- `lib/widgets/` - reusable UI widgets/components
- `lib/utils/` - constants, endpoints, helpers, enums, routes, failures
- `lib/store/` - app store state and observers
- `lib/l10n/` - localization ARB files and generated localization code

## Prerequisites

Install and verify:

1. Flutter SDK (matching Dart `^3.9.0`)
2. Xcode (for iOS builds)
3. Android Studio + Android SDK (for Android builds)
4. CocoaPods (`sudo gem install cocoapods`) for iOS dependencies

Useful checks:

```bash
flutter --version
flutter doctor
```

## Setup Guide

1. Clone the repository and open it in Cursor/VS Code/Android Studio.
2. Install dependencies:

```bash
flutter pub get
```

3. Ensure Firebase config files exist and match your app bundle IDs:
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`
4. If release signing is needed for Android, configure `android/key.properties`.
5. For iOS only, install pods:

```bash
cd ios
pod install
cd ..
```

## Run Guide

### Run on iOS Simulator / Device

```bash
flutter run -d ios
```

### Run on Android Emulator / Device

```bash
flutter run -d android
```

### Select a specific device

```bash
flutter devices
flutter run -d <device_id>
```

## Build Guide

### Android APK

```bash
flutter build apk --release
```

### Android App Bundle

```bash
flutter build appbundle --release
```

### iOS (release)

```bash
flutter build ios --release
```

## Localization

App localization files are in `lib/l10n/` (`app_en.arb`, `app_de.arb`).
Flutter code generation for localization is enabled in `pubspec.yaml` (`flutter: generate: true`).

## Notes for Development

- API base URL is defined in `lib/utils/api_endpoints.dart`.
- App bootstrapping and dependency injection are initialized in `lib/main.dart`.
- Chat endpoint uses stream responses; request/response logging is handled in `lib/services/api_service.dart`.

## Troubleshooting

- **Dependency issues**
  - Run `flutter clean && flutter pub get`
- **iOS pod issues**
  - Run `cd ios && pod repo update && pod install`
- **Device not detected**
  - Run `flutter doctor` and verify simulator/emulator is running

## Helpful Commands

```bash
flutter analyze
flutter test
```
