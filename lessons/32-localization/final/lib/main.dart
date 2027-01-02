import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';

import 'pages/home_page.dart';
import 'services/reminder_service.dart';
import 'state/habit_store.dart';
import 'theme.dart';

Future<void> main() async {
  // Plugins can only be used once Flutter is ready.
  WidgetsFlutterBinding.ensureInitialized();
  await reminders.init();
  runApp(
    ChangeNotifierProvider(
      create: (context) => HabitStore()..load(),
      child: const HabitDailyApp(),
    ),
  );
}

class HabitDailyApp extends StatelessWidget {
  const HabitDailyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HabitDaily',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomePage(),
    );
  }
}
