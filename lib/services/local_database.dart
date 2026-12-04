import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:giong_ba_ke/core/models/local_models.dart';

class LocalDatabaseException implements Exception {
  const LocalDatabaseException(this.message);

  final String message;

  @override
  String toString() => 'LocalDatabaseException: $message';
}

class LocalDatabaseCorruptionException extends LocalDatabaseException {
  const LocalDatabaseCorruptionException()
      : super('Cơ sở dữ liệu bị hỏng. Dữ liệu chưa bị xóa.');
}

class LocalDatabase {
  LocalDatabase({
    this.databaseName = 'giong_ba_ke.db',
    this._databaseFactory,
  });

  static const schemaVersion = 1;

  final String databaseName;
  final DatabaseFactory? _databaseFactory;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final factory = _databaseFactory ?? databaseFactory;
    try {
      final db = await factory.openDatabase(
        databaseName,
        options: OpenDatabaseOptions(
          version: schemaVersion,
          onConfigure: (db) async {
            await db.execute('PRAGMA foreign_keys = ON');
          },
          onCreate: _onCreate,
          onUpgrade: _onUpgrade,
          onDowngrade: onDatabaseVersionChangeError,
        ),
      );
      await _verifyIntegrity(db);
      _database = db;
      return db;
    } on DatabaseException catch (error) {
      final message = error.toString().toLowerCase();
      if (message.contains('malformed') ||
          message.contains('corrupt') ||
          message.contains('not a database')) {
        throw const LocalDatabaseCorruptionException();
      }
      throw const LocalDatabaseException(
        'Không thể mở cơ sở dữ liệu cục bộ.',
      );
    } on LocalDatabaseException {
      rethrow;
    }
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.transaction((txn) async {
      await txn.execute('''
        CREATE TABLE schema_meta (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');
      await txn.execute('''
        CREATE TABLE word_progress (
          word_id TEXT PRIMARY KEY,
          playback_count INTEGER NOT NULL DEFAULT 0 CHECK(playback_count >= 0),
          last_played_at TEXT,
          favorite INTEGER NOT NULL DEFAULT 0 CHECK(favorite IN (0,1)),
          parent_marked_spoken INTEGER NOT NULL DEFAULT 0
            CHECK(parent_marked_spoken IN (0,1)),
          updated_at TEXT
        )
      ''');
      await txn.execute('''
        CREATE TABLE daily_plan (
          plan_date TEXT PRIMARY KEY,
          word_ids TEXT NOT NULL,
          plan_version INTEGER NOT NULL DEFAULT 1
        )
      ''');
      await txn.execute('''
        CREATE TABLE settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');
      await txn.insert('schema_meta', {
        'key': 'schema_version',
        'value': version.toString(),
      });
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    throw LocalDatabaseException(
      'Không hỗ trợ nâng cấp cơ sở dữ liệu từ $oldVersion lên $newVersion.',
    );
  }

  Future<void> _verifyIntegrity(Database db) async {
    final rows = await db.rawQuery('PRAGMA quick_check');
    if (rows.isEmpty || rows.first.values.first != 'ok') {
      throw const LocalDatabaseCorruptionException();
    }
  }

  Future<void> recordPlayback(String wordId) async {
    await _runTransaction((txn) async {
      final now = DateTime.now().toUtc().toIso8601String();
      await txn.rawInsert(
        '''
        INSERT INTO word_progress (
          word_id, playback_count, last_played_at, updated_at
        ) VALUES (?, 1, ?, ?)
        ON CONFLICT(word_id) DO UPDATE SET
          playback_count = playback_count + 1,
          last_played_at = excluded.last_played_at,
          updated_at = excluded.updated_at
        ''',
        [wordId, now, now],
      );
    });
  }

  Future<void> setFavorite(String wordId, bool favorite) async {
    await _upsertWordFlag(wordId, 'favorite', favorite);
  }

  Future<void> setParentMarkedSpoken(
    String wordId,
    bool parentMarkedSpoken,
  ) async {
    await _upsertWordFlag(
      wordId,
      'parent_marked_spoken',
      parentMarkedSpoken,
    );
  }

  Future<void> _upsertWordFlag(
    String wordId,
    String column,
    bool value,
  ) async {
    if (column != 'favorite' && column != 'parent_marked_spoken') {
      throw ArgumentError.value(column, 'column');
    }
    await _runTransaction((txn) async {
      final now = DateTime.now().toUtc().toIso8601String();
      await txn.rawInsert(
        '''
        INSERT INTO word_progress (
          word_id, $column, updated_at
        ) VALUES (?, ?, ?)
        ON CONFLICT(word_id) DO UPDATE SET
          $column = excluded.$column,
          updated_at = excluded.updated_at
        ''',
        [wordId, value ? 1 : 0, now],
      );
    });
  }

  Future<WordProgress?> getWordProgress(String wordId) async {
    final db = await database;
    final rows = await db.query(
      'word_progress',
      where: 'word_id = ?',
      whereArgs: [wordId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return WordProgress.fromMap(rows.first);
  }

  Future<List<WordProgress>> getAllWordProgress() async {
    final db = await database;
    final rows = await db.query(
      'word_progress',
      orderBy: 'updated_at DESC',
    );
    return rows.map(WordProgress.fromMap).toList(growable: false);
  }

  Future<void> saveDailyPlan(DailyPlan plan) async {
    await _runTransaction((txn) async {
      await txn.insert(
        'daily_plan',
        {
          'plan_date': plan.planDate,
          'word_ids': jsonEncode(plan.wordIds),
          'plan_version': 1,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<DailyPlan?> getDailyPlan(String planDate) async {
    final db = await database;
    final rows = await db.query(
      'daily_plan',
      where: 'plan_date = ?',
      whereArgs: [planDate],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final ids = jsonDecode(rows.first['word_ids'] as String);
    if (ids is! List) {
      throw const LocalDatabaseException(
        'Dữ liệu kế hoạch hàng ngày không hợp lệ.',
      );
    }
    return DailyPlan(
      planDate: planDate,
      wordIds: ids.cast<String>(),
    );
  }

  Future<void> saveSetting(String key, Object value) async {
    await _runTransaction((txn) async {
      await txn.insert(
        'settings',
        {'key': key, 'value': jsonEncode(value)},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<Object?> getSetting(String key) async {
    final db = await database;
    final rows = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['value'] as String);
  }

  Future<AppSettings> getAppSettings() async {
    final autoplay = await getSetting('autoplay') as bool? ?? false;
    final childLock = await getSetting('child_lock') as bool? ?? false;
    final playbackSpeed =
        (await getSetting('playback_speed') as num?)?.toDouble() ?? 1.0;
    final enabledRaw = await getSetting('enabled_topics');
    final enabledTopics = enabledRaw is List
        ? enabledRaw.cast<String>()
        : const ['animals', 'food', 'shapes', 'family'];
    final orientation =
        await getSetting('orientation') as String? ?? 'portrait';
    return AppSettings(
      autoplay: autoplay,
      childLock: childLock,
      playbackSpeed: playbackSpeed,
      enabledTopics: enabledTopics,
      orientation: orientation,
    );
  }

  Future<void> saveAppSettings(AppSettings settings) async {
    await _runTransaction((txn) async {
      for (final entry in {
        'autoplay': settings.autoplay,
        'child_lock': settings.childLock,
        'playback_speed': settings.playbackSpeed,
        'enabled_topics': settings.enabledTopics,
        'orientation': settings.orientation,
      }.entries) {
        await txn.insert(
          'settings',
          {'key': entry.key, 'value': jsonEncode(entry.value)},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> _runTransaction(Future<void> Function(Transaction) action) async {
    final db = await database;
    await db.transaction(action);
  }
}
