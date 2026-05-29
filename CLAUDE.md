# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Install dependencies
flutter pub get

# Run on a device
flutter devices
flutter run -d <device_id>

# Lint & analyze
flutter analyze

# Tests
flutter test

# Code generation (Riverpod, Freezed)
dart run build_runner build --delete-conflicting-outputs

# Localization (run after editing .arb files)
flutter gen-l10n

# Build
flutter build apk --release
flutter build appbundle --release
flutter build ios --release

# iOS pods (after flutter pub get)
cd ios && pod install

# Clean build artifacts
flutter clean && flutter pub get
```

## Architecture

**State management hybrid:** GetX handles DI and most controllers; Riverpod (with `riverpod_annotation` + code generation) is used exclusively for the subscription store (`lib/store/`).

- **GetX** (`Get.put` / `Get.find`): Services and feature controllers are registered in `main.dart` and fetched via `Get.find<T>()` inside controllers.
- **Riverpod** (`@riverpod` annotation): `StoreManager` in `lib/store/store_manager.dart` manages RevenueCat subscription state using a generated `AsyncNotifier`. Run `build_runner` when modifying `store_manager.dart` or `store_state.dart`.

**Module structure** (`lib/modules/<feature>/`): Each feature module follows a consistent layered layout:
- `models/` — plain Dart models
- `repository/` — data access layer (wraps `ApiService`), returns `Either<Failure, T>` (dartz)
- `controllers/` — GetX controllers that call repositories and hold reactive state
- `views/` — Flutter screens

**Modules:** `auth`, `chat`, `pet_profile`, `notifications`, `profile`, `subscription`

**Shared services** (`lib/services/`):
- `ApiService` — Dio-based HTTP client with `Authorization: Bearer <token>` and `X-Device-ID` headers injected per request via interceptors
- `StorageService` — GetStorage for non-sensitive data (onboarding, preferences)
- `SecureStorage` — `flutter_secure_storage` for JWT token and user ID
- `SubscriptionAccessService` — checks whether AI access is restricted (free users after 3 days)
- `NotificationService` — Firebase Messaging + flutter_local_notifications

**API base URL** is set in `lib/utils/api_endpoints.dart`. Switch the commented-out line to point to the correct backend (local or production).

**Localization:** German-only UI (`locale: Locale('de')`). ARB files are in `lib/l10n/`. Generated classes are checked in (`app_localizations*.dart`). After editing ARBs run `flutter gen-l10n`.

**Routing:** Navigation uses `Get.to<T>()` / `Get.off<T>()` directly (the GoRouter-based `app_router.dart` is fully commented out and unused).

**Freezed models** (`lib/store/store_state.dart`): Requires code generation. Run `build_runner` after any changes.

**In-app purchases:** RevenueCat SDK (`purchases_flutter`). API keys live in `lib/store/store_secret.dart` (not committed — keep out of source control). `StoreManager` handles initialization, purchase, restore, and user ID sync.

**Chat streaming:** The chat endpoint (`/chat/stream`) returns a streamed response. The `AiChatController` subscribes to a `StreamSubscription` and cancels it in `onClose`.
