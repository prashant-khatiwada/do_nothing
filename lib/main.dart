import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:do_nothing/screens/home_screen.dart';
import 'package:do_nothing/services/notifications_service.dart';
import 'package:do_nothing/services/settings_service.dart';
import 'package:do_nothing/services/zen_coins_service.dart';
import 'package:do_nothing/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationsService.initialize();

  final settingsService = SettingsService();
  final coinsService = ZenCoinsService();

  await Future.wait([
    settingsService.load(),
    coinsService.load(),
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsService),
        ChangeNotifierProvider.value(value: coinsService),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Do Nothing',
      theme: AppTheme.theme,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
