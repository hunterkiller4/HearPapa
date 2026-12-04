# Security

## Supported scope

This Android-first Flutter application is an offline child-directed picture
book. The security boundary is the private app process and app-private storage,
not DRM or an absolute extraction-protection guarantee.

## Implemented boundaries

- Android backup and device transfer are disabled for app private domains.
- SQLite progress and settings remain in app-private storage.
- The manifest sets `usesCleartextTraffic="false"`.
- The release source manifest does not request Internet, camera, microphone,
  location, contacts, or storage permissions.
- Release builds use R8/ProGuard and Flutter obfuscation where documented.
- Protected media uses AES-256-GCM with a 12-byte nonce and 16-byte
  authentication tag.
- Android Keystore wraps the in-app asset key; plaintext media is not written
  to public storage or cache.
- Audio is stopped for app lifecycle changes and interruptions. There is no
  automatic resume after an interruption or app restoration.

## Offline asset limitation

An offline application can contain or access the key required to decrypt its
packaged assets. Android Keystore and obfuscation raise extraction cost but do
not make the packaged key inaccessible to a determined device/APK attacker.
The project does not claim absolute copy protection.

## Sensitive reporting

Do not commit release signing credentials, asset keys, real family media,
database exports, or device logs. Report media failures without logging key,
plaintext asset, or database contents.

## Dependency and build review

The direct dependencies are Flutter, Material UI, `just_audio`,
`audio_session`, `cryptography`, `sqflite`, and `path_provider`. Run:

```powershell
flutter pub outdated
flutter analyze
flutter test
flutter build apk --release
```

before a distribution build. Automated dependency review and real-device
validation remain required for a final release.

## Dependency snapshot

Direct packages in `pubspec.lock` include `just_audio`, `audio_session`,
`cryptography`, `sqflite`, `path_provider`, and `material_ui`. No source or
manifest in this repository declares analytics, ads, Firebase, tracking,
camera, microphone, location, or network behavior. Package maintenance,
published versions, and licenses must be checked again at release time.
The lockfile pins transitive package versions for reproducibility.

## Screenshot protection

This app does not set Android `FLAG_SECURE` because no justified sensitive
screen requires it and doing so can break legitimate accessibility or device
sharing behavior. It does not prevent screenshots, screen recording,
assistive-capture surfaces, or Android device tools. Parent-only controls
remain an application gate, not an operating-system security boundary.
