import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/habit.dart';

/// The days of [month], a week per row from Monday, checked-in days filled.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({super.key, required this.habit, required this.month});

  final Habit habit;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    // DateTime.weekday is 1 for Monday, so a month starting on Monday
    // needs no empty cells before day 1.
    final offset = DateTime(month.year, month.month).weekday - 1;
    final today = DateTime.now();
    final locale = Localizations.localeOf(context).languageCode;
    // 2024-01-01 was a Monday: its week gives the weekday letters.
    final weekdays = [
      for (var day = 1; day <= 7; day++)
        DateFormat('EEEEE', locale).format(DateTime(2024, 1, day)),
    ];
    return Column(
      children: [
        Row(
          children: [
            for (final name in weekdays)
              Expanded(child: Center(child: Text(name))),
          ],
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemCount: offset + days,
          itemBuilder: (context, index) {
            if (index < offset) return const SizedBox.shrink();
            final day = DateTime(month.year, month.month, index - offset + 1);
            final done = habit.isDoneOn(day);
            return Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: done ? colors.primary : colors.surfaceContainerHighest,
                shape: BoxShape.circle,
                border: DateUtils.isSameDay(day, today)
                    ? Border.all(color: colors.primary, width: 2)
                    : null,
              ),
              // Shrinks the number when the system font size is large.
              child: FittedBox(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    '${day.day}',
                    style: TextStyle(color: done ? colors.onPrimary : null),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
