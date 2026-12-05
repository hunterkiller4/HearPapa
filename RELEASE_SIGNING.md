# Release signing

No signing credential is stored in this repository. Configure a private Android
keystore outside source control and set these environment variables before
building the release APK or app bundle:

```powershell
$env:HEARPA_RELEASE_STORE_FILE = "C:\private\giong-ba-ke.jks"
$env:HEARPA_RELEASE_STORE_PASSWORD = "..."
$env:HEARPA_RELEASE_KEY_ALIAS = "giong-ba-ke"
$env:HEARPA_RELEASE_KEY_PASSWORD = "..."

flutter build apk --release --obfuscate --split-debug-info=build\symbols
flutter build appbundle --release --obfuscate --split-debug-info=build\symbols

Remove-Variable env:HEARPA_RELEASE_STORE_PASSWORD
Remove-Variable env:HEARPA_RELEASE_KEY_PASSWORD
Remove-Variable env:HEARPA_RELEASE_STORE_FILE
Remove-Variable env:HEARPA_RELEASE_KEY_ALIAS
```

If these variables are absent, the Gradle release build falls back to the local
debug signing key. That fallback must not be used for Play distribution.
