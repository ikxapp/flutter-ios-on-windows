// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get settings => '设置';

  @override
  String get addHabit => '添加习惯';

  @override
  String get noHabits => '还没有习惯';

  @override
  String get noHabitsHint => '点 + 添加你的第一个习惯。';

  @override
  String get today => '今天';

  @override
  String doneOfTotal(int done, int total) {
    return '已完成 $done/$total';
  }

  @override
  String get checkIn => '打卡';

  @override
  String streak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '连续 $count 天',
      zero: '今天开始吧',
    );
    return '$_temp0';
  }

  @override
  String get newHabit => '新习惯';

  @override
  String get editHabit => '编辑习惯';

  @override
  String get name => '名称';

  @override
  String get nameHint => '例如：喝水';

  @override
  String get nameRequired => '请输入名称';

  @override
  String get icon => '图标';

  @override
  String get save => '保存';

  @override
  String get edit => '编辑';

  @override
  String get thisMonth => '本月';

  @override
  String get quoteFailed => '今天的每日一句没有加载出来。';

  @override
  String get retry => '重试';

  @override
  String get dailyReminder => '每日提醒';

  @override
  String get dailyReminderHint => '每天提醒你打卡';

  @override
  String get reminderTime => '提醒时间';

  @override
  String get notificationsDenied => '请在系统设置里打开 HabitDaily 的通知。';
}
