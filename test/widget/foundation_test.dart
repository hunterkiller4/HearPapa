import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:giong_ba_ke/core/config/app_router.dart';
import 'package:giong_ba_ke/core/data/topic_data.dart';
import 'package:giong_ba_ke/features/home/presentation/home_screen.dart';
import 'package:giong_ba_ke/features/topics/presentation/topic_screen.dart';
import 'package:giong_ba_ke/core/theme/app_theme.dart';
import 'package:giong_ba_ke/widgets/audio_button.dart';
import 'package:giong_ba_ke/widgets/shared_image_placeholder.dart';
import 'package:giong_ba_ke/widgets/topic_card.dart';
import 'package:giong_ba_ke/core/models/vocabulary_entry.dart';
import 'package:giong_ba_ke/core/config/media_config.dart';
import 'package:giong_ba_ke/features/word_detail/presentation/word_detail_screen.dart';
import 'package:giong_ba_ke/features/sentence_builder/presentation/sentence_builder_screen.dart';
import 'package:giong_ba_ke/features/picture_story/presentation/picture_story_screen.dart';
import 'package:giong_ba_ke/features/parent_dashboard/presentation/parent_gate_screen.dart';
import 'package:giong_ba_ke/features/parent_dashboard/presentation/parent_dashboard_screen.dart';
import 'package:giong_ba_ke/widgets/database_scope.dart';
import 'package:giong_ba_ke/services/local_database.dart';
import 'package:giong_ba_ke/widgets/audio_scope.dart';
import 'package:giong_ba_ke/services/audio_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:giong_ba_ke/core/models/local_models.dart';

void main() {
  testWidgets('home shows all four topic cards', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: HomeScreen()),
    );

    expect(find.byType(TopicCard), findsNWidgets(4));
    expect(find.text('Động vật'), findsOneWidget);
    expect(find.text('Đồ ăn & đồ uống'), findsOneWidget);
    expect(find.text('Màu sắc & hình học'), findsOneWidget);
    expect(find.text('Gia đình & đồ vật'), findsOneWidget);
  });

  testWidgets('topic navigation opens the selected topic', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        initialRoute: AppRouter.home,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Động vật'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(TopicScreen), findsOneWidget);
    expect(find.text('Động vật'), findsWidgets);
  });

  testWidgets('shared placeholder and audio controls render safely',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SizedBox(
                width: 200,
                height: 150,
                child: SharedImagePlaceholder(),
              ),
              AudioButton(onPressed: null, enabled: false),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(SharedImagePlaceholder), findsOneWidget);
    expect(find.byType(AudioButton), findsOneWidget);
  });

  test('topic data has the four phase-one topics', () {
    expect(TopicData.topics, hasLength(4));
    expect(TopicData.byId('food').title, 'Đồ ăn & đồ uống');
  });

  test('router exposes foundation routes', () {
    expect(AppRouter.splash, '/');
    expect(AppRouter.home, '/home');
    expect(AppRouter.topic, '/topic');
    expect(AppRouter.parentGate, '/parent-gate');
    expect(AppRouter.parentDashboard, '/parent-dashboard');
  });

  testWidgets('word detail shows content and previous/next controls',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final entries = [_entry('one', 'con mèo'), _entry('two', 'con chó')];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: WordDetailScreen(entries: entries, initialIndex: 0),
      ),
    );

    expect(find.text('con mèo'), findsWidgets);
    expect(find.text('Hai từ'), findsOneWidget);
    expect(find.text('Ba từ'), findsOneWidget);
    expect(find.text('Cùng bé nói'), findsOneWidget);
    expect(find.text('Từ trước'), findsOneWidget);
    expect(find.text('Từ sau'), findsOneWidget);

    await tester.tap(find.text('Từ sau'));
    await tester.pump();
    expect(find.text('con chó'), findsWidgets);
  });

  testWidgets('sentence builder changes text and resets', (tester) async {
    final entries = [_entry('one', 'con mèo'), _entry('two', 'con chó')];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SentenceBuilderScreen(entries: entries),
      ),
    );

    expect(find.text('Chọn các từ ở dưới'), findsOneWidget);
    await tester.tap(find.text('con mèo nhỏ'));
    await tester.pump();
    expect(find.text('con mèo nhỏ.'), findsOneWidget);

    await tester.tap(find.text('Làm lại'));
    await tester.pump();
    expect(find.text('Chọn các từ ở dưới'), findsOneWidget);
  });

  testWidgets('picture-story prototype is clearly labeled', (tester) async {
    final entries = [_entry('one', 'con mèo')];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: PictureStoryScreen(entries: entries),
      ),
    );

    expect(find.text('Chuyện tranh mẫu'), findsOneWidget);
    expect(
      find.text('Nguyên mẫu minh họa; chưa nhận diện hay đọc ảnh.'),
      findsOneWidget,
    );
  });

  testWidgets('foundation screens adapt to a small phone width',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SentenceBuilderScreen(entries: [_entry('one', 'con mèo')]),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SentenceBuilderScreen), findsOneWidget);
  });

  testWidgets('parent gate requires a hold and confirmation', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ParentGateScreen()),
    );

    expect(find.text('Giữ nút trong 3 giây'), findsOneWidget);
    expect(find.textContaining('Không dùng cho trẻ nhỏ'), findsOneWidget);

    final gesture =
        await tester.startGesture(tester.getCenter(find.byKey(const Key('parent-gate-hold'))));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Đã giữ đủ 3 giây'), findsOneWidget);

    await gesture.up();
    await tester.pump();

    expect(find.textContaining('Đã giữ đủ 3 giây'), findsOneWidget);
    await tester.tap(find.byKey(const Key('parent-gate-hold')));
    await tester.pumpAndSettle();
    expect(find.text('Mở khu vực cha mẹ?'), findsOneWidget);
  });

  testWidgets('parent dashboard loads settings and default autoplay',
      (tester) async {
    sqfliteFfiInit();
    final database = LocalDatabase(
      databaseName: ':memory:',
      databaseFactory: databaseFactoryFfi,
    );

    await tester.pumpWidget(
      DatabaseScope(
        database: database,
        child: AudioScope(
          service: AudioService(),
          child: const MaterialApp(
            home: ParentDashboardScreen(
              initialSettings: AppSettings(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Khu vực cha mẹ'), findsOneWidget);
    expect(find.text('Tự phát theo dãy'), findsOneWidget);
    await database.close();
  });
}

VocabularyEntry _entry(String id, String word) {
  return VocabularyEntry(
    id: id,
    word: word,
    imageReference: MediaConfig.placeholderImage,
    audioReference: MediaConfig.placeholderAudio,
    twoWordPhrases: ['$word nhỏ', '$word to'],
    threeWordPhrases: ['đây là $word', '$word của bé'],
    sentences: ['Con nhìn thấy $word.'],
    parentPrompt: 'Hãy chỉ vào $word và trò chuyện cùng bé.',
    topicId: 'animals',
    contentVersion: 1,
  );
}
