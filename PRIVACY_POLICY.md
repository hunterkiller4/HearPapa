# Privacy Policy

**Product:** Giọng Ba Kể  
**Audience:** Families, including children aged 18–36 months

## Data stored locally

The app stores:

- playback counts and timestamps;
- favorite words;
- parent-marked spoken words;
- a daily plan;
- autoplay, child-lock, playback-speed, topic, and orientation settings.

This data is kept in an SQLite database in private app storage. It is not sent
to an account or backend.

## No network or tracking

The application has no account, analytics, advertising, tracking SDK,
speech-recognition service, AI service, or external content download in its
current source. It does not request Internet, microphone, camera, or location
permission.

Debug and profile builds contain the development Internet permission so Flutter
hot reload and debugging can operate. The reviewed release manifest has no
Internet permission.

## Backup and transfer

Android backup and full-backup settings are disabled. Backup and device-transfer
rules exclude root, file, database, shared-preference, and external domains.
Supported-device behavior must still be verified on real Android versions.

## Deletion and uninstall

An app-data deletion or uninstall removes the private local database and app
settings according to Android behavior. The app does not provide a separate
cloud copy or remote deletion process.

## Media

Real photographs and father's voice are not included in the current
placeholder-only build. Future production assets will remain offline. Missing
or corrupt media is reported as unavailable; the app does not generate speech
with TTS.

## Parental controls

The parent dashboard is separate from the child-facing experience and uses a
hold and confirm gate. Android App Pinning must be enabled by a parent in
device settings; the app cannot lock or control the entire device.

## Screenshot limitations

The app does not enable Android screenshot blocking. It cannot prevent screen
shots, recordings, or captures performed by the operating system or installed
screen-sharing tools.

## Current limitation

No real-device privacy or policy audit has been completed. Store disclosures
must describe the exact release artifact and current Google Play declarations
at submission time.
