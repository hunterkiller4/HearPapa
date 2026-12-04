import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:giong_ba_ke/core/config/media_config.dart';
import 'package:giong_ba_ke/core/models/vocabulary_entry.dart';
import 'package:giong_ba_ke/core/validation/vocabulary_validator.dart';

class VocabularyRepository {
  VocabularyRepository({
    AssetBundle? assetBundle,
  }) : _assetBundle = assetBundle ?? rootBundle;

  static const assetPath = 'assets/data/vocabulary.json';

  final AssetBundle _assetBundle;
  List<VocabularyEntry>? _entries;

  Future<List<VocabularyEntry>> load() async {
    if (_entries != null) return List.unmodifiable(_entries!);

    final jsonText = await _assetBundle.loadString(assetPath);
    final decoded = jsonDecode(jsonText);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Tập dữ liệu từ vựng không hợp lệ.');
    }

    final schemaVersion = decoded['schemaVersion'];
    final rawEntries = decoded['entries'];
    if (schemaVersion is! int || rawEntries is! List) {
      throw const FormatException(
        'Thiếu schemaVersion hoặc danh sách entries.',
      );
    }

    final entries = <VocabularyEntry>[];
    for (final rawEntry in rawEntries) {
      if (rawEntry is! Map) {
        throw const FormatException('Một mục từ vựng không phải JSON object.');
      }
      entries.add(
        VocabularyEntry.fromJson(Map<String, dynamic>.from(rawEntry)),
      );
    }

    VocabularyValidator.validate(entries, schemaVersion);
    _entries = entries;
    return List.unmodifiable(entries);
  }

  Future<List<VocabularyEntry>> forTopic(String topicId) async {
    final entries = await load();
    return entries
        .where((entry) => entry.topicId == topicId)
        .toList(growable: false);
  }

  Future<bool> isPlaceholderAudioAvailable() async {
    try {
      await _assetBundle.load(MediaConfig.placeholderAudio);
      return true;
    } catch (_) {
      return false;
    }
  }
}
