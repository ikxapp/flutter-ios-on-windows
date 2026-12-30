import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/month_calendar.dart';
import '../widgets/progress_ring.dart';
import 'add_habit_page.dart';

class HabitDetailPage extends StatelessWidget {
  const HabitDetailPage({super.key, required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    // Rebuild when the habit is edited.
    context.watch<HabitStore>();
    final today = DateTime.now();
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(habit.name),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddHabitPage(habit: habit),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Hero(
            tag: 'habit-icon-${habit.id}',
            child: Icon(
              habit.icon,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Center(child: ProgressRing(value: habit.monthRate(today, today))),
          const SizedBox(height: 8),
          Center(child: Text('This month', style: textTheme.labelLarge)),
          Center(child: Text('${habit.streak(today)} day streak')),
          const SizedBox(height: 24),
          Text(
            DateFormat('MMMM yyyy').format(today),
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          MonthCalendar(habit: habit, month: today),
        ],
      ),
    );
  }
}
