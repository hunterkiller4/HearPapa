import 'package:giong_ba_ke/core/config/media_config.dart';
import 'package:giong_ba_ke/core/models/vocabulary_entry.dart';

class VocabularyValidationException implements Exception {
  const VocabularyValidationException(this.message);

  final String message;

  @override
  String toString() => 'VocabularyValidationException: $message';
}

class VocabularyValidator {
  const VocabularyValidator._();

  static const topicIds = <String>[
    'animals',
    'food',
    'shapes',
    'family',
  ];

  static void validate(List<VocabularyEntry> entries, int schemaVersion) {
    if (schemaVersion != 1) {
      throw const VocabularyValidationException(
        'Phiên bản schema không được hỗ trợ.',
      );
    }
    if (entries.length != 100) {
      throw VocabularyValidationException(
        'Dữ liệu phải có đúng 100 mục, hiện có ${entries.length}.',
      );
    }

    final ids = <String>{};
    for (final entry in entries) {
      if (ids.contains(entry.id)) {
        throw VocabularyValidationException('ID bị trùng: ${entry.id}');
      }
      ids.add(entry.id);

      if (!topicIds.contains(entry.topicId)) {
        throw VocabularyValidationException(
          'Topic không hợp lệ: ${entry.topicId}',
        );
      }
      if (entry.contentVersion < 1) {
        throw VocabularyValidationException(
          'Phiên bản nội dung không hợp lệ: ${entry.id}',
        );
      }
      if (entry.twoWordPhrases.length != 2 ||
          entry.threeWordPhrases.length != 2 ||
          entry.sentences.isEmpty) {
        throw VocabularyValidationException(
          'Cấu trúc câu chưa đầy đủ: ${entry.id}',
        );
      }
      if (entry.imageReference != MediaConfig.placeholderImage ||
          entry.audioReference != MediaConfig.placeholderAudio) {
        throw VocabularyValidationException(
          'Tham chiếu media phải dùng placeholder chung: ${entry.id}',
        );
      }
      if (entry.imageReference.contains('..') ||
          entry.audioReference.contains('..')) {
        throw VocabularyValidationException(
          'Tham chiếu media không hợp lệ: ${entry.id}',
        );
      }
      if (entry.parentPrompt.trim().isEmpty) {
        throw VocabularyValidationException(
          'Thiếu gợi ý dành cho cha mẹ: ${entry.id}',
        );
      }
    }

    for (final topicId in topicIds) {
      final count =
          entries.where((entry) => entry.topicId == topicId).length;
      if (count != 25) {
        throw VocabularyValidationException(
          'Topic $topicId phải có 25 mục, hiện có $count.',
        );
      }
    }
  }
}
