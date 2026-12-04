import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';

class AssetEncryptionTool {
  const AssetEncryptionTool();

  static const keyVersion = 1;

  Future<List<Map<String, dynamic>>> encryptDirectory({
    required Directory sourceDirectory,
    required Directory outputDirectory,
    required List<String> logicalPaths,
    required SecretKey key,
  }) async {
    await outputDirectory.create(recursive: true);
    final entries = <Map<String, dynamic>>[];

    for (final logicalPath in logicalPaths) {
      final source = File('${sourceDirectory.path}/${logicalPath.replaceAll('/', Platform.pathSeparator)}');
      if (!await source.exists()) {
        throw ArgumentError('Thiếu media nguồn: $logicalPath');
      }
      final plaintext = await source.readAsBytes();
      final digest = await Sha256().hash(plaintext);
      final sha256 = digest.bytes
          .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
          .join();

      final secretBox = await AesGcm.with256bits().encrypt(
        plaintext,
        secretKey: key,
        aad: utf8.encode(logicalPath),
      );
      final encrypted = secretBox.concatenation();
      final keyVersion = AssetEncryptionTool.keyVersion;
      final relativePath = logicalPath.replaceAll('\\', '/');
      final encryptedPath =
          'assets/encrypted/$keyVersion/$relativePath.enc';
      final output = File(
        '${outputDirectory.path}/$keyVersion/$relativePath.enc',
      );
      await output.parent.create(recursive: true);
      await output.writeAsBytes(encrypted, flush: true);

      entries.add({
        'logicalPath': logicalPath,
        'encryptedPath': encryptedPath,
        'sha256': sha256,
        'plaintextSize': plaintext.length,
        'keyVersion': AssetEncryptionTool.keyVersion,
      });
    }

    entries.sort(
      (a, b) =>
          (a['logicalPath'] as String).compareTo(b['logicalPath'] as String),
    );
    return entries;
  }
}

Future<void> main(List<String> arguments) async {
  if (arguments.length != 3) {
    stderr.writeln(
      'Usage: dart run tool/encrypt_assets.dart <source-dir> <output-dir> <key-base64>',
    );
    exitCode = 64;
    return;
  }

  try {
    final keyBytes = base64Decode(arguments[2]);
    if (keyBytes.length != 32) {
      throw ArgumentError('Key must be exactly 32 bytes.');
    }
    final source = Directory(arguments[0]);
    final output = Directory(arguments[1]);
    final logicalPaths = await _mediaPaths(source);
    final entries = await const AssetEncryptionTool().encryptDirectory(
      sourceDirectory: source,
      outputDirectory: output,
      logicalPaths: logicalPaths,
      key: SecretKey(keyBytes),
    );
    final manifest = {
      'schemaVersion': 1,
      'keyVersion': AssetEncryptionTool.keyVersion,
      'nonceLength': 12,
      'tagLength': 16,
      'assets': entries,
    };
    final manifestFile = File('${output.path}/manifest.json');
    await manifestFile.parent.create(recursive: true);
    await manifestFile.writeAsString(
      const JsonEncoder.withIndent('  ').convert(manifest),
      flush: true,
    );
    stdout.writeln('Encrypted ${entries.length} asset(s).');
  } catch (error) {
    stderr.writeln('Asset encryption failed: $error');
    exitCode = 1;
  }
}

Future<List<String>> _mediaPaths(Directory source) async {
  final paths = <String>[];
  await for (final entity in source.list(recursive: true)) {
    if (entity is File) {
      final relative = entity.path
          .substring(source.path.length)
          .replaceAll(Platform.pathSeparator, '/')
          .replaceFirst(RegExp('^/'), '');
      final extension = relative.toLowerCase();
      if (extension.endsWith('.png') ||
          extension.endsWith('.jpg') ||
          extension.endsWith('.jpeg') ||
          extension.endsWith('.webp') ||
          extension.endsWith('.mp3') ||
          extension.endsWith('.m4a')) {
        paths.add(relative);
      }
    }
  }
  return paths;
}
