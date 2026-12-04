import 'package:flutter_test/flutter_test.dart';
import 'package:giong_ba_ke/core/config/media_config.dart';
import 'package:giong_ba_ke/core/models/vocabulary_entry.dart';
import 'package:giong_ba_ke/core/validation/vocabulary_validator.dart';
import 'package:giong_ba_ke/data/vocabulary_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('repository loads exactly 100 valid entries offline', () async {
    final repository = VocabularyRepository();

    final entries = await repository.load();

    expect(entries, hasLength(100));
    expect(await repository.forTopic('animals'), hasLength(25));
    expect(await repository.forTopic('food'), hasLength(25));
    expect(await repository.forTopic('shapes'), hasLength(25));
    expect(await repository.forTopic('family'), hasLength(25));
  });

  test('all entries use the centralized placeholder references', () async {
    final entries = await VocabularyRepository().load();

    for (final entry in entries) {
      expect(entry.imageReference, MediaConfig.placeholderImage);
      expect(entry.audioReference, MediaConfig.placeholderAudio);
      expect(entry.twoWordPhrases, hasLength(2));
      expect(entry.threeWordPhrases, hasLength(2));
      expect(entry.sentences, isNotEmpty);
    }
  });

  test('repository reports missing placeholder audio honestly', () async {
    final available =
        await VocabularyRepository().isPlaceholderAudioAvailable();

    expect(available, isFalse);
  });

  test('validator rejects duplicate IDs', () {
    final first = _validEntry('duplicate');
    final duplicate = _validEntry('duplicate');

    expect(
      () => VocabularyValidator.validate(
        List<VocabularyEntry>.from([first, duplicate]),
        1,
      ),
      throwsA(isA<VocabularyValidationException>()),
    );
  });

  test('validator rejects an incorrect topic count', () {
    final entries = List.generate(
      100,
      (index) => index == 99
          ? _validEntry('id-$index', topicId: 'unknown')
          : _validEntry('id-$index'),
    );

    expect(
      () => VocabularyValidator.validate(entries, 1),
      throwsA(isA<VocabularyValidationException>()),
    );
  });
}

VocabularyEntry _validEntry(
  String id, {
  String topicId = 'animals',
}) {
  return VocabularyEntry(
    id: id,
    word: 'con mèo',
    imageReference: MediaConfig.placeholderImage,
    audioReference: MediaConfig.placeholderAudio,
    twoWordPhrases: const ['con mèo', 'mèo nhỏ'],
    threeWordPhrases: const ['đây là con mèo', 'con mèo của bé'],
    sentences: const ['Con nhìn thấy con mèo.'],
    parentPrompt: 'Hãy chỉ vào con mèo và trò chuyện cùng bé.',
    topicId: topicId,
    contentVersion: 1,
  );
}
