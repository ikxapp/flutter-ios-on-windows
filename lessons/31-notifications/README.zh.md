# 31 每日提醒通知

English: [README.md](README.md)

<!-- video -->
**视频**：[Bilibili](https://www.bilibili.com/video/BV1p2mgzBELp) · [YouTube](https://youtu.be/DL5PpDz_334)
<!-- /video -->

**代码**：起点 [start](start) ｜ 完成 [final](final)

## 本课目标

- 知道本地通知是什么，为什么要先申请权限
- 会用 flutter_local_notifications 按手机时区定时发通知
- 会让通知每天同一时间重复，并在设置页开关

## 1 申请权限

本地通知（local notification）由 App 自己定时，不需要服务器。iOS 要先征得用户同意，也就是申请权限（permission），而且授权弹窗每次安装只出现一次。时间还要按手机所在的时区（time zone）算，不能用 UTC。

装三个包：

```powershell
flutter pub add flutter_local_notifications timezone flutter_timezone
```

新建 `lib/services/reminder_service.dart`。`init` 先设置好时区，再初始化插件。注意 iOS 这里把三个 `request...Permission` 都设成 `false`：不在启动时就弹窗，等用户在设置页打开开关时再申请。

```dart
Future<void> init() async {
  // Scheduled times need the phone's time zone, not UTC.
  tz.initializeTimeZones();
  final zone = await FlutterTimezone.getLocalTimezone();
  tz.setLocalLocation(tz.getLocation(zone.identifier));
  await _plugin.initialize(
    settings: const InitializationSettings(
      // Ask for permission later, when the user turns the reminder on.
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );
}

/// Shows the system permission alert (only the first time). False if denied.
Future<bool> requestPermission() async {
  final ios = _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();
  return await ios?.requestPermissions(alert: true, sound: true) ?? false;
}
```

## 2 定时通知

`scheduleDaily` 算出今天这个时间，如果已经过了就改成明天，再用 `zonedSchedule` 定时（schedule）：

```dart
Future<void> scheduleDaily(TimeOfDay time) async {
  final now = tz.TZDateTime.now(tz.local);
  var next = tz.TZDateTime(
    tz.local,
    now.year,
    now.month,
    now.day,
    time.hour,
    time.minute,
  );
  if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
  await _plugin.zonedSchedule(
    id: _reminderId,
    scheduledDate: next,
    title: 'Time to check in',
    body: 'Keep your streak going today.',
    notificationDetails: const NotificationDetails(
      iOS: DarwinNotificationDetails(),
      android: AndroidNotificationDetails('reminders', 'Reminders'),
    ),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    // Repeat every day at the same time.
    matchDateTimeComponents: DateTimeComponents.time,
  );
}

Future<void> cancel() => _plugin.cancel(id: _reminderId);
```

插件要在 Flutter 准备好之后才能用，所以 `main` 改成异步，先调用 `ensureInitialized`：

```dart
Future<void> main() async {
  // Plugins can only be used once Flutter is ready.
  WidgetsFlutterBinding.ensureInitialized();
  await reminders.init();
```

设置页 `lib/pages/settings_page.dart` 用的是学过的东西：一个开关 `SwitchListTile`，一个用 `showTimePicker` 选时间的列表行，设置存在 shared_preferences 里（完整代码见 [final](final/lib/pages/settings_page.dart)）。关键是打开开关时先申请权限：

```dart
Future<void> _toggle(bool on) async {
  if (on && !await reminders.requestPermission()) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Turn on notifications for HabitDaily in Settings.'),
      ),
    );
```

开关和时间一变，就保存设置，然后定时或取消：

```dart
if (_enabled) {
  await reminders.scheduleDaily(_time);
} else {
  await reminders.cancel();
}
```

首页 AppBar 右上角加一个设置按钮，push 到 `SettingsPage`。最后，为了 App 开着时也能弹出提醒，在 `ios/Runner/AppDelegate.swift` 里加两行：

```swift
import UserNotifications
```

```swift
    // Lets flutter_local_notifications show reminders while the app is open.
    UNUserNotificationCenter.current().delegate = self
```

这是插件包，又改了 Swift 代码，要停止运行，重新 Build & Run。

<!-- img: permission.png — 打开开关时弹出的通知授权 -->

## 3 每天重复

把提醒时间设成一两分钟后，等它弹出来。`matchDateTimeComponents: DateTimeComponents.time` 的意思是只匹配“时和分”，所以每天这个时间都会再提醒一次。

<!-- img: notification.png — 手机上弹出的提醒 -->

## 易错点：拒绝过一次就不会再弹

用户点了“不允许”以后，再申请也不会弹窗了，只能请用户去“设置 → 通知”里打开。所以要在用户主动打开开关时才申请，并在被拒绝时告诉他去哪里改。

## 小结

- 本地通知由 App 自己定时，不需要服务器
- 在用户打开开关时申请权限
- 按手机时区定时，只匹配时分就每天重复

## 本课术语

| 中文 | English |
|---|---|
| 本地通知 | local notification |
| 权限 | permission |
| 时区 | time zone |
| 定时 | schedule |

## 让 AI 来做

> 用 flutter_local_notifications 加一个每日提醒：在设置页打开时申请通知权限，按手机时区每天固定时间重复。

## 课后练习

1. 今天已经全部打卡的话，就不发提醒。
