class WordProgress {
  const WordProgress({
    required this.wordId,
    this.playbackCount = 0,
    this.lastPlayedAt,
    this.favorite = false,
    this.parentMarkedSpoken = false,
    this.updatedAt,
  });

  final String wordId;
  final int playbackCount;
  final DateTime? lastPlayedAt;
  final bool favorite;
  final bool parentMarkedSpoken;
  final DateTime? updatedAt;

  Map<String, Object?> toMap() => {
        'word_id': wordId,
        'playback_count': playbackCount,
        'last_played_at': lastPlayedAt?.toIso8601String(),
        'favorite': favorite ? 1 : 0,
        'parent_marked_spoken': parentMarkedSpoken ? 1 : 0,
        'updated_at': updatedAt?.toIso8601String(),
      };

  factory WordProgress.fromMap(Map<String, Object?> map) => WordProgress(
        wordId: map['word_id'] as String,
        playbackCount: map['playback_count'] as int,
        lastPlayedAt: _fromIso(map['last_played_at']),
        favorite: (map['favorite'] as int) != 0,
        parentMarkedSpoken: (map['parent_marked_spoken'] as int) != 0,
        updatedAt: _fromIso(map['updated_at']),
      );

  static DateTime? _fromIso(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}

class DailyPlan {
  const DailyPlan({
    required this.planDate,
    required this.wordIds,
  });

  final String planDate;
  final List<String> wordIds;
}

class AppSettings {
  const AppSettings({
    this.autoplay = false,
    this.childLock = false,
    this.playbackSpeed = 1.0,
    this.enabledTopics = const ['animals', 'food', 'shapes', 'family'],
    this.orientation = 'portrait',
  });

  final bool autoplay;
  final bool childLock;
  final double playbackSpeed;
  final List<String> enabledTopics;
  final String orientation;

  AppSettings copyWith({
    bool? autoplay,
    bool? childLock,
    double? playbackSpeed,
    List<String>? enabledTopics,
    String? orientation,
  }) {
    return AppSettings(
      autoplay: autoplay ?? this.autoplay,
      childLock: childLock ?? this.childLock,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      enabledTopics: enabledTopics ?? this.enabledTopics,
      orientation: orientation ?? this.orientation,
    );
  }
}
