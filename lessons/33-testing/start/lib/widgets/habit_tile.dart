import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/habit.dart';
import '../pages/habit_detail_page.dart';
import '../state/habit_store.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({super.key, required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final done = habit.isDoneOn(today);
    final streak = habit.streak(today);
    final l10n = AppLocalizations.of(context);
    return ListTile(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => HabitDetailPage(habit: habit)),
      ),
      leading: Hero(tag: 'habit-icon-${habit.id}', child: Icon(habit.icon)),
      title: Text(habit.name),
      subtitle: Text(l10n.streak(streak)),
      trailing: IconButton(
        onPressed: done
            ? null
            : () => context.read<HabitStore>().checkIn(habit),
        tooltip: l10n.checkIn,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            // A new key tells AnimatedSwitcher that the child changed.
            key: ValueKey(done),
            color: done ? Theme.of(context).colorScheme.primary : null,
          ),
        ),
      ),
    );
  }
}
