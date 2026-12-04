import 'dart:convert';

import 'package:flutter/services.dart';

class AssetKeyStoreException implements Exception {
  const AssetKeyStoreException(this.message);

  final String message;

  @override
  String toString() => 'AssetKeyStoreException: $message';
}

class AssetKeyStore {
  const AssetKeyStore({
    MethodChannel? channel,
  }) : _channel = channel ??
            const MethodChannel('com.giongbake.app/asset_key');

  final MethodChannel _channel;

  Future<bool> isAvailable() async {
    try {
      return await _channel.invokeMethod<bool>('isKeystoreAvailable') ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<List<int>> prepareAndRead(String base64Key) async {
    try {
      await _channel.invokeMethod<void>(
        'prepareAssetKey',
        {'keyBase64': base64Key},
      );
      final result = await _channel.invokeMethod<String>('readAssetKey');
      if (result == null || result.isEmpty) {
        throw const AssetKeyStoreException(
          'Không thể đọc khóa media từ Android Keystore.',
        );
      }
      return base64Decode(result);
    } on MissingPluginException {
      throw const AssetKeyStoreException(
        'Android Keystore không khả dụng trong môi trường chạy.',
      );
    } on PlatformException catch (error) {
      throw AssetKeyStoreException(
        'Không thể chuẩn bị khóa media: ${error.code}',
      );
    }
  }

  Future<void> clear() async {
    try {
      await _channel.invokeMethod<void>('clearAssetKey');
    } on PlatformException {
      // Best-effort cleanup only; no plaintext media is cached.
    }
  }
}
