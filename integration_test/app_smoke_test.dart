import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:integration_test/integration_test.dart';
import 'package:giong_ba_ke/main.dart';
import 'package:giong_ba_ke/core/models/local_models.dart';
import 'package:giong_ba_ke/services/local_database.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('offline app opens and navigates to a topic', (tester) async {
    await tester.pumpWidget(const MainApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Giọng Ba Kể'), findsWidgets);
    expect(find.text('Động vật'), findsWidgets);

    await tester.tap(find.text('Động vật').first);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('25 từ trong chủ đề'), findsOneWidget);
  });

  testWidgets('offline parent gate is accessible and confirmation is explicit',
      (tester) async {
    await tester.pumpWidget(const MainApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Bé muốn khám phá chủ đề nào?'), findsOneWidget);
    expect(find.byType(IconButton), findsOneWidget);
    await tester.tap(find.byType(IconButton).first);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Cổng cha mẹ'), findsOneWidget);
  });

  testWidgets('offline settings survive database reopen', (tester) async {
    final database = LocalDatabase();
    await database.saveAppSettings(
      const AppSettings(
        autoplay: false,
        childLock: true,
        playbackSpeed: 1.0,
      ),
    );
    await database.close();

    final reopened = LocalDatabase();
    final settings = await reopened.getAppSettings();
    await reopened.close();

    expect(settings.autoplay, isFalse);
    expect(settings.childLock, isTrue);
  });
}
