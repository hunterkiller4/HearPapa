import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:giong_ba_ke/main.dart';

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
}
