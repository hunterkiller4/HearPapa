# Data Retention

## Local records

The SQLite database stores only word progress, daily plans, and application
settings. It is stored in private app storage and is excluded from Android
cloud backup and device transfer rules.

## Retention

- Playback records remain until app data is cleared or the app is uninstalled.
- Favorites and parent-marked spoken words remain until app data is cleared,
  the app is uninstalled, or a future in-app deletion feature removes them.
- The current app does not implement automatic expiry or remote retention.
- Progress, favorite, and speech states are stored separately.

## Corruption

The app performs a SQLite integrity check and reports corruption without
silently deleting database files or progress.

## Deletion

Users can clear app data or uninstall the app to remove all local records.
Because no backend exists, the app cannot recover or remotely delete those
records.
