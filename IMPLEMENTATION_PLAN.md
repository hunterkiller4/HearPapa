# HearPapa Implementation Plan

## Product goal

Build **Giọng Ba Kể**, an offline-first Vietnamese talking picture book for
children aged 18–36 months. Children explore real photographs and hear their
father's recorded voice; parents use the content to encourage everyday
conversation.

The app is a supplementary parent-child activity, not a game, language test,
speech-recognition tool, diagnostic product, or replacement for caregiver
interaction. Priorities are child safety and privacy, offline operation,
reliable audio, media protection, toddler-friendly usability, maintainability,
and release readiness.

## Product constraints

- Android-first Flutter application; package ID: `com.giongbake.app`.
- Vietnamese UI, portrait-first, responsive on phones.
- No accounts, backend, cloud sync, analytics, ads, tracking, AI, speech
  recognition, or external content downloads.
- Do not request Internet, microphone, camera, or location permissions unless a
  documented technical requirement makes one unavoidable.
- Keep user data in private app storage; disable cloud backup and device
  transfer for private data.
- Autoplay is off by default. Never force system volume or unexpectedly resume
  audio after interruption or app restoration.
- Use one shared placeholder image and one shared placeholder audio reference;
  do not generate media for individual vocabulary entries or use TTS.
- Asset protection should make extraction harder, not promise absolute
  protection. Document offline key-management limits.
- No scores, rankings, streak pressure, failure states, or claims of guaranteed
  speech-development outcomes.

## Decisions and project baseline

- Minimum Android version: API 23 (Android 6.0).
- Parent gate: hold for three seconds, then confirm.
- Release signing: configure when release assets are ready; never commit signing
  credentials.
- Flutter/Dart project initialized in this folder with Android package
  `com.giongbake.app`.
- Base project analyzed successfully and a debug APK built successfully.
- Product screens, content, persistence, audio, and encryption are not yet
  implemented.
- No connected Android device or emulator was available during initial setup;
  real-device validation remains outstanding.

## Phases

### Phase 0 — Environment and project inspection

- [x] Inspect the target folder before initializing the Flutter project.
- [x] Confirm Flutter and Dart SDK availability.
- [x] Confirm Android SDK/platform availability and identify setup limitations.
- [x] Confirm no Android device or emulator is currently connected.
- [x] Initialize a Flutter Android project and set the application ID.
- [x] Run dependency resolution and static analysis.
- [x] Build a debug APK.
- [ ] Recheck Android command-line tools, SDK licenses, Java/Gradle compatibility,
  and a real device or emulator when device testing begins.

**Exit criteria:** The project is reproducible with the documented toolchain;
environment blockers are recorded rather than hidden.

### Phase 1 — Project foundation and design system

- [x] Establish the modular, feature-oriented `lib/` structure for core
  configuration, theme, models, data, services, providers, features, and widgets.
- [x] Define centralized color, typography, spacing, radius, and component
  tokens from the product specification.
- [x] Select and bundle a Vietnamese-capable local font, checking licensing.
- [x] Establish navigation and dependency-injection patterns only where useful.
- [x] Implement the branded splash screen and child-friendly home screen.
- [x] Implement topic navigation and reusable image, topic-card, and audio-button
  components.
- [x] Use a graceful shared visual placeholder until real photography is
  supplied.
- [x] Add responsive layouts, large touch targets, font scaling, semantics, and
  reduced-motion support where appropriate.
- [x] Update README with prerequisites, setup, run/build commands, and structure.
- [x] Add focused widget tests for the screens and shared components.

**Exit criteria:** A runnable, polished foundation with splash, home, and topic
navigation; centralized theme; no unnecessary permissions or network behavior.

### Phase 2 — Content schema, vocabulary, and placeholders

- [x] Define a versioned vocabulary schema and stable content IDs.
- [x] Create exactly 100 Vietnamese vocabulary entries across four categories,
  with 25 entries each:
  - Động vật
  - Đồ ăn & đồ uống
  - Màu sắc & hình học
  - Gia đình & đồ vật
- [x] Include the specified word, media references, two two-word phrases, two
  three-word phrases, short sentences, parent prompt, topic ID, and content
  version for each entry.
- [x] Validate unique IDs, required fields, valid Vietnamese JSON, natural
  age-appropriate language, and valid media references.
- [x] Centralize placeholder image/audio configuration and graceful missing-media
  behavior.
- [x] Implement a testable `VocabularyRepository` that separates content from
  presentation.
- [x] Add parsing, validation, and repository tests.

**Exit criteria:** All four topics load exactly 100 valid entries offline using
shared placeholders; missing audio is reported honestly, never treated as
successful playback.

### Phase 3 — Learning experience and extended activities

- [x] Implement topic lists and word detail pages with image, word, playback,
  phrases, sentences, parent prompt, and previous/next navigation.
- [x] Implement a gentle sentence builder with sample playback and reset; no
  score or failure state.
- [x] Implement a clearly labeled picture-story prototype using placeholder
  media; do not imply image recognition.
- [x] Verify layouts at small and large phone sizes, different aspect ratios,
  and increased system font scaling.
- [x] Add focused widget tests for topic, word detail, sentence builder, and
  picture-story prototype.

**Exit criteria:** The core picture-book journey works without real media and
remains understandable to a child who cannot read.

### Phase 4 — Audio playback and lifecycle

- [x] Evaluate and add only necessary maintained audio dependencies
  (`just_audio`/`audio_session` where appropriate).
- [x] Implement a dedicated audio service for local play, pause, resume, replay,
  speed, stop, and disposal.
- [x] Prevent overlapping playback and stop the previous item when a new one is
  selected.
- [x] Handle audio focus, calls and other interruptions, headphone removal,
  foreground/background transitions, missing or corrupt files, and resource
  cleanup.
- [x] Do not auto-resume after interruption or app restoration without an
  explicit user action.
- [x] Keep default playback at natural speed and never change device volume.
- [x] Test media behavior with a valid supplied sample when available; do not
  fabricate a sample recording or use TTS.

**Exit criteria:** Audio failures are surfaced safely, playback is predictable,
and no sensitive media is logged or left in public storage.

### Phase 5 — Local database and progress

- [x] Select and add Drift/SQLite only after confirming package compatibility and
  permissions.
- [x] Implement versioned tables for word progress, daily plan, and settings.
- [x] Persist playback counts/timestamps, favorites, parent-marked spoken words,
  autoplay, child lock, playback speed, enabled topics, and orientation.
- [x] Keep playback, favorite, and parent-reported speech states distinct.
- [x] Use stable IDs, transactions, safe migrations, and corruption handling;
  never silently delete progress.
- [x] Add database, settings, progress, and migration tests.

**Exit criteria:** Local state survives app updates and migrations; storage and
backup behavior match the privacy policy.

### Phase 6 — Parent experience and child safety

- [x] Implement the agreed hold-three-seconds-and-confirm parental gate.
- [x] Add a parent dashboard for topics, daily content, autoplay, child lock,
  favorites, history, parent-marked spoken words, speed, media status, and
  settings.
- [x] Keep parent controls separate from the child-facing experience.
- [x] Make autoplay opt-in, sequential, parent-configurable, and interruptible.
- [x] Implement child lock and explain Android App Pinning; do not claim the app
  can lock the entire operating system.
- [x] Verify important controls, gate behavior, semantics, and no accidental
  setting access with widget tests.

**Exit criteria:** Parent-only functions are gated, autoplay is off by default,
and all child-lock limitations are stated accurately.

### Phase 7 — Asset security and release protection

- [x] Document the threat model and offline encryption limitations before
  introducing protected production assets.
- [x] Design AES-256-GCM handling with a unique cryptographically random nonce,
  authentication-tag verification, key versioning, and vetted libraries; do
  not invent cryptography.
- [x] Implement a reproducible build-time asset validation/encryption tool and
  encrypted manifest without committing keys or secrets.
- [x] Implement key and secure-storage boundaries, using Android Keystore where
  appropriate; explicitly document that an offline packaged asset key cannot
  be made secret from a determined reverse engineer.
- [x] Decrypt images in memory and render them from memory; avoid persistent
  plaintext media.
- [x] For audio, prove the chosen playback approach works; if temporary files
  are unavoidable, use private cache, minimize lifetime, and clean up safely.
- [x] Configure release obfuscation, split debug information, and R8/ProGuard
  where applicable; distinguish obfuscation from encryption.
- [x] Inspect release artifacts, permissions, plaintext assets, key exposure,
  caches, temporary files, logs, and debug artifacts.
- [x] Add encryption, authentication-tag, corrupted/missing asset, manifest,
  key-version, and cleanup tests.

**Exit criteria:** The encryption pipeline and release checks are reproducible
and tested; no claim of absolute copy protection is made.

### Phase 8 — Privacy, security, and required documentation

- [x] Create `SECURITY.md`, `PRIVACY_POLICY.md`, `DATA_RETENTION.md`,
  `ASSET_SECURITY.md`, `ASSET_GUIDE.md`, `DESIGN_SYSTEM.md`, and
  `PLAY_STORE_RELEASE_CHECKLIST.md`.
- [x] Ensure privacy documents describe implemented behavior, local storage,
  backup exclusions, deletion/uninstall consequences, permissions, and
  limitations.
- [x] Review source and merged Android manifests plus transitive dependency
  permissions; remove unnecessary permissions, especially Internet.
- [ ] Verify cloud backup and device-transfer exclusions on supported Android
  versions.
- [x] Evaluate screenshot protection only for justified screens; document
  `FLAG_SECURE` limitations.
- [x] Review dependencies for maintenance, compatibility, licensing,
  permissions, and telemetry.
- [ ] Review child-directed Play requirements; do not assert compliance without
  checking current policies and actual behavior.

**Exit criteria:** Documentation matches implementation and privacy/security
checks have evidence; unperformed audits are clearly marked incomplete.

### Phase 9 — Quality assurance and release preparation

- [x] Run `flutter analyze`, unit tests, widget tests, integration tests, and
  security checks; fix all critical issues.
- [ ] Test offline startup, navigation, media, progress, migrations,
  interruptions, lifecycle recovery, and missing/corrupt content.
- [x] Test on an Android emulator and, where possible, small/large screens,
  font scaling, Android versions, and low-memory conditions.
- [x] Inspect the merged manifest and release APK/AAB contents and permissions.
- [ ] Prepare app icon, store screenshots, Vietnamese description (and English
  if needed), target-audience/data-safety declarations, and content rating.
- [ ] Configure private release signing outside source control.
- [x] Build and verify release APK; record exact outputs and test results.
- [ ] Verify and produce a release AAB with native symbol stripping.
- [x] Produce a final report distinguishing implemented/verified,
  implemented/unverified, planned, and blocked items.

**Exit criteria:** Release artifacts build and are inspected; device and policy
limitations are disclosed; no unverified acceptance item is reported as done.

## Key risks and dependencies

- **Recording and photo assets:** Real father's voice and licensed photographs
  must be supplied before production media quality can be validated. Until
  then, use only centralized placeholders.
- **Android toolchain/device:** The initial machine had no connected emulator or
  device. Device-level behavior cannot be considered verified until one is
  available.
- **Offline asset confidentiality:** An app that must decrypt packaged assets
  offline necessarily contains or can access decryption material. Keystore,
  obfuscation, and encryption raise extraction cost but cannot guarantee
  secrecy.
- **Audio playback from encrypted content:** Validate the selected implementation
  before depending on an encrypted custom source or temporary-file strategy.
- **Child-directed distribution:** Store requirements and declarations must be
  checked against current policies at release time.

## Definition of done

The MVP is complete only when its required screens and 100-entry dataset work
offline; audio, progress, parent controls, migrations, privacy settings, and
asset handling are tested; the merged manifest and release artifact have been
inspected; required documentation is accurate; and analysis, relevant tests,
and Android release builds have actually passed. Report known limitations
without overstating verification.
