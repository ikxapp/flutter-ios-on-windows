# 31 Daily reminder notifications

中文：[README.zh.md](README.zh.md)

<!-- video -->
**Video**: [Bilibili](https://www.bilibili.com/video/BV1p2mgzBELp) · [YouTube](https://youtu.be/DL5PpDz_334)
<!-- /video -->

**Code**: [start](start) | [final](final)

## Goals

- Know what local notifications are, and why permission comes first
- Schedule notifications in the phone's time zone with flutter_local_notifications
- Repeat a notification at the same time every day, with an on/off switch in settings

## 1 Asking for permission

A local notification is scheduled by the app itself; no server needed. iOS asks the user first — that's the permission — and the permission alert shows only once per install. Times must also follow the phone's time zone, not UTC.

Install three packages:

```powershell
flutter pub add flutter_local_notifications timezone flutter_timezone
```

Create `lib/services/reminder_service.dart`. `init` sets up the time zone, then initializes the plugin. Note that the three iOS `request...Permission` settings are `false`: no alert at launch; we ask when the user turns the switch on in settings.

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

## 2 Scheduling a notification

`scheduleDaily` works out that time today, moves it to tomorrow if it has passed, and schedules it with `zonedSchedule`:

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

Plugins work only once Flutter is ready, so `main` becomes async and calls `ensureInitialized` first:

```dart
Future<void> main() async {
  // Plugins can only be used once Flutter is ready.
  WidgetsFlutterBinding.ensureInitialized();
  await reminders.init();
```

The settings page, `lib/pages/settings_page.dart`, uses things we know: a `SwitchListTile`, a row that picks a time with `showTimePicker`, and the settings saved in shared_preferences (full code in [final](final/lib/pages/settings_page.dart)). The key part: ask for permission when the switch is turned on:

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

When the switch or time changes, save the settings, then schedule or cancel:

```dart
if (_enabled) {
  await reminders.scheduleDaily(_time);
} else {
  await reminders.cancel();
}
```

Add a settings button to the home page AppBar that pushes `SettingsPage`. Finally, so reminders also show while the app is open, add two lines to `ios/Runner/AppDelegate.swift`:

```swift
import UserNotifications
```

```swift
    // Lets flutter_local_notifications show reminders while the app is open.
    UNUserNotificationCenter.current().delegate = self
```

That's a plugin plus a Swift change, so stop the app and Build & Run again.

<!-- img: permission.png — the notification permission alert when the switch is turned on -->

## 3 Repeating daily

Set the reminder a minute or two ahead and wait for it. `matchDateTimeComponents: DateTimeComponents.time` matches only the hour and minute, so it fires again at that time every day.

<!-- img: notification.png — the reminder on the phone -->

## Common mistake: one "Don't Allow" and the alert never returns

After the user taps Don't Allow, asking again shows nothing; they can only turn it on in Settings → Notifications. So ask only when the user turns the switch on, and tell them where to change it if they declined.

## Summary

- Local notifications are scheduled by the app itself, no server
- Ask for permission when the user turns the switch on
- Schedule in the phone's time zone; matching only hour and minute repeats daily

## Key terms

| 中文 | English |
|---|---|
| 本地通知 | local notification |
| 权限 | permission |
| 时区 | time zone |
| 定时 | schedule |

## Ask AI

> Add a daily reminder with flutter_local_notifications: ask for notification permission when it's turned on in settings, and repeat every day at a fixed time in the phone's time zone.

## Exercises

1. Skip the reminder when every habit is already checked in today.
