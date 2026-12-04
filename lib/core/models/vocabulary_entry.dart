class VocabularyEntry {
  const VocabularyEntry({
    required this.id,
    required this.word,
    required this.imageReference,
    required this.audioReference,
    required this.twoWordPhrases,
    required this.threeWordPhrases,
    required this.sentences,
    required this.parentPrompt,
    required this.topicId,
    required this.contentVersion,
  });

  final String id;
  final String word;
  final String imageReference;
  final String audioReference;
  final List<String> twoWordPhrases;
  final List<String> threeWordPhrases;
  final List<String> sentences;
  final String parentPrompt;
  final String topicId;
  final int contentVersion;

  factory VocabularyEntry.fromJson(Map<String, dynamic> json) {
    return VocabularyEntry(
      id: _requiredString(json, 'id'),
      word: _requiredString(json, 'word'),
      imageReference: _requiredString(json, 'imageReference'),
      audioReference: _requiredString(json, 'audioReference'),
      twoWordPhrases: _requiredStringList(json, 'twoWordPhrases'),
      threeWordPhrases: _requiredStringList(json, 'threeWordPhrases'),
      sentences: _requiredStringList(json, 'sentences'),
      parentPrompt: _requiredString(json, 'parentPrompt'),
      topicId: _requiredString(json, 'topicId'),
      contentVersion: _requiredInt(json, 'contentVersion'),
    );
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Thiếu trường chuỗi bắt buộc: $key');
    }
    return value;
  }

  static int _requiredInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! int) {
      throw FormatException('Thiếu trường số nguyên bắt buộc: $key');
    }
    return value;
  }

  static List<String> _requiredStringList(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];
    if (value is! List ||
        value.any((item) => item is! String || item.trim().isEmpty)) {
      throw FormatException('Thiếu danh sách chuỗi bắt buộc: $key');
    }
    return value.cast<String>();
  }
}
