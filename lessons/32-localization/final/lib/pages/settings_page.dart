import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import '../services/reminder_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _enabled = false;
  TimeOfDay _time = const TimeOfDay(hour: 20, minute: 0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _enabled = prefs.getBool('reminderOn') ?? false;
      _time = TimeOfDay(
        hour: prefs.getInt('reminderHour') ?? 20,
        minute: prefs.getInt('reminderMinute') ?? 0,
      );
    });
  }

  /// Saves the settings and schedules or cancels the reminder.
  Future<void> _apply() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reminderOn', _enabled);
    await prefs.setInt('reminderHour', _time.hour);
    await prefs.setInt('reminderMinute', _time.minute);
    if (_enabled) {
      await reminders.scheduleDaily(_time);
    } else {
      await reminders.cancel();
    }
  }

  Future<void> _toggle(bool on) async {
    if (on && !await reminders.requestPermission()) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.notificationsDenied)));
      return;
    }
    setState(() => _enabled = on);
    await _apply();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked == null) return;
    setState(() => _time = picked);
    await _apply();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          SwitchListTile(
            title: Text(l10n.dailyReminder),
            subtitle: Text(l10n.dailyReminderHint),
            value: _enabled,
            onChanged: _toggle,
          ),
          ListTile(
            enabled: _enabled,
            leading: const Icon(Icons.schedule),
            title: Text(l10n.reminderTime),
            trailing: Text(_time.format(context)),
            onTap: _pickTime,
          ),
        ],
      ),
    );
  }
}
