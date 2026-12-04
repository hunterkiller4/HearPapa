import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:giong_ba_ke/core/crypto/protected_asset_service.dart';
import '../../tool/encrypt_assets.dart';

void main() {
  test('asset encryption tool creates AES-GCM envelope and manifest entry',
      () async {
    final temp = await Directory.systemTemp.createTemp('hearpa_asset_test');
    addTearDown(() => temp.delete(recursive: true));
    final source = Directory('${temp.path}/source');
    final output = Directory('${temp.path}/output');
    await source.create();
    await File('${source.path}/photo.png').writeAsBytes([1, 2, 3, 4]);

    final key = SecretKey(List<int>.filled(32, 7));
    final entries = await const AssetEncryptionTool().encryptDirectory(
      sourceDirectory: source,
      outputDirectory: output,
      logicalPaths: const ['photo.png'],
      key: key,
    );

    expect(entries, hasLength(1));
    expect(entries.first['logicalPath'], 'photo.png');
    expect(entries.first['keyVersion'], 1);
    expect(entries.first['plaintextSize'], 4);

    final encryptedFile = File(
      '${output.path}/1/photo.png.enc',
    );
    expect(await encryptedFile.exists(), isTrue);

    final encrypted = await encryptedFile.readAsBytes();
    final secretBox = SecretBox.fromConcatenation(
      encrypted,
      nonceLength: 12,
      macLength: 16,
    );
    final plaintext = await AesGcm.with256bits().decrypt(
      secretBox,
      secretKey: key,
      aad: 'photo.png'.codeUnits,
    );
    expect(plaintext, [1, 2, 3, 4]);
  });

  test('wrong key fails AES-GCM authentication', () async {
    final algorithm = AesGcm.with256bits();
    final secretBox = await algorithm.encrypt(
      [1, 2, 3, 4],
      secretKey: SecretKey(List<int>.filled(32, 1)),
      aad: 'photo.png'.codeUnits,
    );

    await expectLater(
      algorithm.decrypt(
        secretBox,
        secretKey: SecretKey(List<int>.filled(32, 2)),
        aad: 'photo.png'.codeUnits,
      ),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
  });

  test('corrupted ciphertext fails AES-GCM authentication', () async {
    final algorithm = AesGcm.with256bits();
    final secretBox = await algorithm.encrypt(
      [1, 2, 3, 4],
      secretKey: SecretKey(List<int>.filled(32, 1)),
      aad: 'photo.png'.codeUnits,
    );
    final corruptedBytes = secretBox.cipherText.toList();
    corruptedBytes[0] ^= 1;
    final corrupted = SecretBox(
      corruptedBytes,
      nonce: secretBox.nonce,
      mac: secretBox.mac,
    );

    await expectLater(
      algorithm.decrypt(
        corrupted,
        secretKey: SecretKey(List<int>.filled(32, 1)),
        aad: 'photo.png'.codeUnits,
      ),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
  });

  test('manifest entry validates key version and plaintext metadata', () {
    final entry = ProtectedAssetManifestEntry.fromJson({
      'logicalPath': 'photo.png',
      'encryptedPath': 'assets/encrypted/1/photo.png.enc',
      'sha256': 'abcd',
      'plaintextSize': 4,
      'keyVersion': 1,
    });

    expect(entry.keyVersion, ProtectedAssetService.supportedKeyVersion);
    expect(entry.plaintextSize, 4);
  });

  test('protected asset service has no persistent plaintext cache API',
      () async {
    final service = ProtectedAssetService();
    await service.clear();
    await expectLater(
      service.decrypt('assets/placeholder/placeholder.png'),
      throwsA(isA<ProtectedAssetException>()),
    );
  });
}
