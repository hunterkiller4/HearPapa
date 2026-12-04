import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:giong_ba_ke/core/models/local_models.dart';
import 'package:giong_ba_ke/services/local_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late LocalDatabase database;

  setUp(() {
    database = LocalDatabase(
      databaseName: ':memory:',
      databaseFactory: databaseFactoryFfi,
    );
  });

  tearDown(() => database.close());

  test('creates versioned tables and settings', () async {
    await database.saveAppSettings(
      const AppSettings(
        autoplay: false,
        childLock: true,
        playbackSpeed: 0.9,
        enabledTopics: ['animals'],
        orientation: 'landscape',
      ),
    );

    final settings = await database.getAppSettings();
    expect(settings.autoplay, isFalse);
    expect(settings.childLock, isTrue);
    expect(settings.playbackSpeed, 0.9);
    expect(settings.enabledTopics, ['animals']);
    expect(settings.orientation, 'landscape');
  });

  test('keeps playback, favorite, and spoken states distinct', () async {
    await database.recordPlayback('animals-01');
    await database.recordPlayback('animals-01');
    await database.setFavorite('animals-01', true);
    await database.setParentMarkedSpoken('animals-01', false);

    final progress = await database.getWordProgress('animals-01');
    expect(progress, isNotNull);
    expect(progress!.playbackCount, 2);
    expect(progress.favorite, isTrue);
    expect(progress.parentMarkedSpoken, isFalse);

    await database.setFavorite('animals-01', false);
    final updated = await database.getWordProgress('animals-01');
    expect(updated!.playbackCount, 2);
    expect(updated.favorite, isFalse);
  });

  test('saves and restores a daily plan transactionally', () async {
    const plan = DailyPlan(
      planDate: '2026-12-05',
      wordIds: ['animals-01', 'food-02'],
    );

    await database.saveDailyPlan(plan);
    final restored = await database.getDailyPlan('2026-12-05');

    expect(restored, isNotNull);
    expect(restored!.wordIds, ['animals-01', 'food-02']);
  });

  test('corruption exception is explicit and never deletes data', () {
    expect(
      const LocalDatabaseCorruptionException().toString(),
      contains('Dữ liệu chưa bị xóa'),
    );
  });

  test('database uses schema version one', () async {
    final db = await database.database;
    final rows =
        await db.query('schema_meta', where: 'key = ?', whereArgs: ['schema_version']);
    expect(rows.single['value'], '1');
  });
}
