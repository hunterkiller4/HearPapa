# Asset build guide

Never commit a media key or signing credential.

1. Put real source media in a private build-input directory outside this repository.
2. Generate a 32-byte key and encode it as Base64.
3. Run:

```powershell
$key = openssl rand -base64 32
dart run tool/encrypt_assets.dart C:\private\source D:\Working\LegoCompareShop\assets\encrypted $key
flutter build apk --release --obfuscate --split-debug-info=build\symbols --dart-define=HEARPA_ASSET_KEY_BASE64=$key
```

The encrypted manifest and `.enc` files may be committed only after all source
media are approved for distribution. Clear `$key` from the shell after the build.
Do not use the placeholder key or the placeholder media as a real production
recording or photograph.

AES-GCM authentication failure means the encrypted package or key is wrong.
The application does not silently replace missing media.
