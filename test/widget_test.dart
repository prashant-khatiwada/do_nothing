import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:do_nothing/main.dart';
import 'package:do_nothing/services/settings_service.dart';
import 'package:do_nothing/services/zen_coins_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('HomeScreen renders 3 tabs and Meditation sound picker', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    final settingsService = SettingsService();
    final coinsService = ZenCoinsService();
    await Future.wait([settingsService.load(), coinsService.load()]);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settingsService),
          ChangeNotifierProvider.value(value: coinsService),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('DO NOTHING'), findsOneWidget);
    expect(find.text('Stillness'), findsOneWidget);
    expect(find.text('Breath'), findsOneWidget);
    expect(find.text('Meditation'), findsOneWidget);
    expect(find.text('Begin Stillness'), findsOneWidget);

    await tester.tap(find.text('Meditation'));
    await tester.pumpAndSettle();

    expect(find.text('Begin Meditation'), findsOneWidget);
    expect(find.text('🔥 Fireplace'), findsOneWidget);
    expect(find.text('🍃 Wind'), findsOneWidget);
    expect(find.text('💧 Stream'), findsOneWidget);
    expect(find.text('⛈️ Thunder'), findsOneWidget);
    expect(find.text('🐦 Birds'), findsOneWidget);
    expect(find.text('🔔 Bowl'), findsOneWidget);

    await tester.tap(find.text('Stillness'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin Stillness'));
    await tester.pumpAndSettle();

    expect(find.text('Choose Stillness Style'), findsOneWidget);
    expect(find.text('Hands Off'), findsOneWidget);
    expect(find.text('Finger Hold'), findsOneWidget);
  });
}
