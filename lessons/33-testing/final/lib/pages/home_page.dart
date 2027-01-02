import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/quote_card.dart';
import '../widgets/today_header.dart';
import 'add_habit_page.dart';
import 'settings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<HabitStore>();
    final habits = store.habits;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('HabitDaily'),
        actions: [
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const QuoteCard(),
            Expanded(
              child: !store.loaded
                  ? const Center(child: CircularProgressIndicator())
                  : habits.isEmpty
                  ? const EmptyState()
                  : _HabitList(
                      habits: habits,
                      done: store.doneOn(DateTime.now()),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddHabitPage()),
        ),
        tooltip: l10n.addHabit,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _HabitList extends StatelessWidget {
  const _HabitList({required this.habits, required this.done});

  final List<Habit> habits;
  final int done;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TodayHeader(done: done, total: habits.length),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Wide screens (iPhone in landscape) get two columns.
              if (constraints.maxWidth < 600) {
                return ListView.builder(
                  itemCount: habits.length,
                  itemBuilder: _buildItem,
                );
              }
              return GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 80,
                ),
                itemCount: habits.length,
                itemBuilder: _buildItem,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildItem(BuildContext context, int index) {
    final colors = Theme.of(context).colorScheme;
    final habit = habits[index];
    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: colors.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Icon(Icons.delete, color: colors.onError),
      ),
      onDismissed: (_) => context.read<HabitStore>().remove(habit),
      child: HabitTile(habit: habit),
    );
  }
}
