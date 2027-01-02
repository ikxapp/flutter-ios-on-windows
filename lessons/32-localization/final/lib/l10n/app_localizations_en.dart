// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settings => 'Settings';

  @override
  String get addHabit => 'Add habit';

  @override
  String get noHabits => 'No habits yet';

  @override
  String get noHabitsHint => 'Tap + to add your first habit.';

  @override
  String get today => 'Today';

  @override
  String doneOfTotal(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get checkIn => 'Check in';

  @override
  String streak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count day streak',
      one: '1 day streak',
      zero: 'Start today',
    );
    return '$_temp0';
  }

  @override
  String get newHabit => 'New habit';

  @override
  String get editHabit => 'Edit habit';

  @override
  String get name => 'Name';

  @override
  String get nameHint => 'e.g. Drink water';

  @override
  String get nameRequired => 'Please enter a name';

  @override
  String get icon => 'Icon';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get thisMonth => 'This month';

  @override
  String get quoteFailed => 'Couldn\'t load today\'s quote.';

  @override
  String get retry => 'Retry';

  @override
  String get dailyReminder => 'Daily reminder';

  @override
  String get dailyReminderHint => 'A notification to check in';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get notificationsDenied =>
      'Turn on notifications for HabitDaily in Settings.';
}
