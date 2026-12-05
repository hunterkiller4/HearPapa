# Giọng Ba Kể

Flutter Android app for an offline-first Vietnamese talking picture book for
toddlers. The package ID is `com.giongbake.app`.

## Prerequisites

- Windows
- Flutter SDK with Dart 3.14 or newer
- Android SDK and platform matching the Flutter toolchain
- Android 6.0 (API 23) or newer for the app
- Java 17

Verify the local environment:

```powershell
flutter doctor -v
flutter --version
```

## Setup

```powershell
flutter pub get
flutter run
```

Run checks and tests:

```powershell
flutter analyze
flutter test
flutter build apk --debug
```

## Project structure

- `lib/core/` - shared configuration, constants, models, data, and theme
- `lib/features/` - splash, home, and topic features
- `lib/widgets/` - reusable placeholder, topic card, and audio components
- `test/` - focused widget and unit tests
- `assets/placeholder/` - shared media placeholders
- `assets/fonts/` - local Vietnamese-capable font
- `assets/data/vocabulary.json` - versioned 100-entry offline vocabulary dataset
- `lib/data/vocabulary_repository.dart` - testable JSON loading and topic access
- `lib/features/word_detail/` - word detail and previous/next navigation
- `lib/features/sentence_builder/` - gentle sample sentence assembly
- `lib/features/picture_story/` - clearly labeled placeholder story prototype
- `lib/services/audio_service.dart` - local playback, interruption, lifecycle, and cleanup handling
- `lib/services/local_database.dart` - versioned SQLite progress, daily plans, and settings
- `lib/features/parent_dashboard/` - gated parent controls and dashboard
- `tool/encrypt_assets.dart` - reproducible AES-GCM asset encryption pipeline
- `ASSET_SECURITY.md` - offline media protection threat model and limits
- `ASSET_GUIDE.md` - private build-input and key-handling procedure
- `SECURITY.md` - security scope and reporting
- `PRIVACY_POLICY.md` - local storage and privacy behavior
- `DATA_RETENTION.md` - retention and deletion behavior
- `DESIGN_SYSTEM.md` - visual and accessibility tokens
- `PLAY_STORE_RELEASE_CHECKLIST.md` - unverified release-policy checklist
- `RELEASE_SIGNING.md` - private environment-based release signing
- `STORE_LISTING_VI.md` - Vietnamese store-listing draft
- `store-assets/app-icon-512.png` - prepared app icon
- `store-assets/screenshots/` - emulator store screenshots
- `android/app/src/main/res/xml/` - Android backup and device-transfer exclusions

The app deliberately has no account, network, microphone, camera, location,
analytics, ads, or cloud-sync behavior. Audio playback is not yet connected;
the shared audio control is intentionally disabled until real local media is
provided.
