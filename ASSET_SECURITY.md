# Asset security

Protected production media is encrypted and authenticated with AES-256-GCM.
The build tool accepts a 32-byte key supplied only through the build
environment, generates a cryptographically random 12-byte nonce per asset,
includes associated logical-path data, and records a SHA-256 plaintext digest
in `assets/encrypted/manifest.json`.

The Android app can provide that key to Android Keystore as a private wrapper
boundary. The wrapper key is generated in AndroidKeyStore and only the wrapped
asset key is stored in private app preferences. This makes extraction harder
but is not absolute protection.

An offline app still must contain or receive the data needed to decrypt
packaged assets. The packaged key or a deterministic build key can be extracted
by determined reverse engineering. The app therefore does not claim copy
protection or confidential media against attackers with local APK/device access.

Decrypted data is held as in-memory bytes only. The app does not write plaintext
images or audio to public storage, cache directories, or temporary files.
Missing, malformed, wrong-key, or authentication-tag failures are reported as
media errors and never treated as successful playback.
