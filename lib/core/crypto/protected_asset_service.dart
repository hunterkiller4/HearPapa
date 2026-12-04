import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';
import 'package:giong_ba_ke/core/crypto/asset_key_store.dart';

class ProtectedAssetException implements Exception {
  const ProtectedAssetException(this.message);

  final String message;

  @override
  String toString() => 'ProtectedAssetException: $message';
}

class ProtectedAssetManifestEntry {
  const ProtectedAssetManifestEntry({
    required this.logicalPath,
    required this.encryptedPath,
    required this.sha256,
    required this.plaintextSize,
    required this.keyVersion,
  });

  final String logicalPath;
  final String encryptedPath;
  final String sha256;
  final int plaintextSize;
  final int keyVersion;

  factory ProtectedAssetManifestEntry.fromJson(Map<String, dynamic> json) {
    return ProtectedAssetManifestEntry(
      logicalPath: json['logicalPath'] as String,
      encryptedPath: json['encryptedPath'] as String,
      sha256: json['sha256'] as String,
      plaintextSize: json['plaintextSize'] as int,
      keyVersion: json['keyVersion'] as int,
    );
  }
}

class ProtectedAssetService {
  ProtectedAssetService({
    AssetBundle? assetBundle,
  }) : _assetBundle = assetBundle ?? rootBundle;

  static const manifestPath = 'assets/encrypted/manifest.json';
  static const supportedKeyVersion = 1;
  static const dartDefineAssetKey = String.fromEnvironment(
    'HEARPA_ASSET_KEY_BASE64',
  );

  final AssetBundle _assetBundle;
  Map<String, ProtectedAssetManifestEntry>? _entries;

  Future<Uint8List?> decrypt(String logicalPath) async {
    await _loadManifest();
    final entry = _entries![logicalPath];
    if (entry == null) return null;
    if (entry.keyVersion != supportedKeyVersion) {
      throw ProtectedAssetException(
        'Phiên bản khóa media không được hỗ trợ.',
      );
    }
    if (dartDefineAssetKey.isEmpty) {
      throw const ProtectedAssetException(
        'Thiếu khóa giải mã media cho bản build này.',
      );
    }

    final keyBytes = await const AssetKeyStore().prepareAndRead(
      dartDefineAssetKey,
    );
    if (keyBytes.length != 32) {
      throw const ProtectedAssetException(
        'Khóa giải mã media phải có đúng 32 byte.',
      );
    }

    final bundleData = await _assetBundle.load(entry.encryptedPath);
    final encrypted = bundleData.buffer.asUint8List(
      bundleData.offsetInBytes,
      bundleData.lengthInBytes,
    );
    const nonceLength = 12;
    const macLength = 16;
    if (encrypted.length < nonceLength + macLength) {
      throw const ProtectedAssetException(
        'Tệp media bị thiếu hoặc không hợp lệ.',
      );
    }

    final nonce = encrypted.sublist(0, nonceLength);
    final cipherText = encrypted.sublist(
      nonceLength,
      encrypted.length - macLength,
    );
    final mac = encrypted.sublist(encrypted.length - macLength);
    final secretBox = SecretBox(
      cipherText,
      nonce: nonce,
      mac: Mac(mac),
    );

    try {
      final plaintext = await AesGcm.with256bits().decrypt(
        secretBox,
        secretKey: SecretKey(keyBytes),
        aad: utf8.encode(logicalPath),
      );
      final bytes = Uint8List.fromList(plaintext);
      if (bytes.length != entry.plaintextSize) {
        throw const ProtectedAssetException(
          'Kích thước media sau giải mã không khớp manifest.',
        );
      }

      final digest = await Sha256().hash(bytes);
      final actual = digest.bytes
          .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
          .join();
      if (actual != entry.sha256) {
        throw const ProtectedAssetException(
          'Không thể xác thực nội dung media.',
        );
      }
      return bytes;
    } on SecretBoxAuthenticationError {
      throw const ProtectedAssetException(
        'Thẻ xác thực media không hợp lệ.',
      );
    } catch (error) {
      if (error is ProtectedAssetException) rethrow;
      throw const ProtectedAssetException(
        'Không thể giải mã media. Tệp bị hỏng hoặc thiếu.',
      );
    }
  }

  Future<void> clear() async {
    _entries = null;
  }

  Future<void> _loadManifest() async {
    if (_entries != null) return;
    try {
      final jsonText = await _assetBundle.loadString(manifestPath);
      final decoded = jsonDecode(jsonText);
      if (decoded is! Map<String, dynamic>) {
        throw const ProtectedAssetException(
          'Manifest media không hợp lệ.',
        );
      }
      if (decoded['schemaVersion'] != 1) {
        throw const ProtectedAssetException(
          'Phiên bản manifest media không được hỗ trợ.',
        );
      }
      final rawEntries = decoded['assets'];
      if (rawEntries is! List) {
        throw const ProtectedAssetException(
          'Manifest media không có danh sách asset.',
        );
      }
      final entries = <String, ProtectedAssetManifestEntry>{};
      for (final rawEntry in rawEntries) {
        if (rawEntry is! Map) continue;
        final entry = ProtectedAssetManifestEntry.fromJson(
          Map<String, dynamic>.from(rawEntry),
        );
        if (entries.containsKey(entry.logicalPath)) {
          throw const ProtectedAssetException(
            'Manifest media có đường dẫn asset trùng.',
          );
        }
        entries[entry.logicalPath] = entry;
      }
      _entries = entries;
    } on FormatException {
      throw const ProtectedAssetException(
        'Manifest media không phải JSON hợp lệ.',
      );
    } catch (_) {
      throw const ProtectedAssetException(
        'Không tìm thấy manifest media.',
      );
    }
  }
}
