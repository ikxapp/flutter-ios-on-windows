import 'package:flutter_test/flutter_test.dart';
import 'package:habit_daily/models/habit.dart';

Habit habitDoneOn(List<DateTime> days) => Habit(
  id: 'test',
  name: 'Test',
  iconKey: 'water',
  createdAt: DateTime(2026, 1, 1),
  checkIns: days,
);

void main() {
  group('streak', () {
    final today = DateTime(2026, 11, 19, 21, 30);

    test('is 0 without check-ins', () {
      expect(habitDoneOn([]).streak(today), 0);
    });

    test('counts today once it is checked in', () {
      final habit = habitDoneOn([
        DateTime(2026, 11, 18),
        DateTime(2026, 11, 19),
      ]);
      expect(habit.streak(today), 2);
    });

    test('keeps yesterday\'s streak before today\'s check-in', () {
      final habit = habitDoneOn([
        DateTime(2026, 11, 17),
        DateTime(2026, 11, 18),
      ]);
      expect(habit.streak(today), 2);
    });

    test('stops at a missed day', () {
      final habit = habitDoneOn([
        DateTime(2026, 11, 16),
        DateTime(2026, 11, 19),
      ]);
      expect(habit.streak(today), 1);
    });

    test('continues across the start of a month', () {
      final habit = habitDoneOn([
        DateTime(2026, 10, 30),
        DateTime(2026, 10, 31),
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 2),
      ]);
      expect(habit.streak(DateTime(2026, 11, 2)), 4);
    });
  });

  test('isDoneOn ignores the time of day', () {
    final habit = habitDoneOn([DateTime(2026, 11, 19)]);
    expect(habit.isDoneOn(DateTime(2026, 11, 19, 23, 59)), isTrue);
    expect(habit.isDoneOn(DateTime(2026, 11, 20)), isFalse);
  });

  test('checkIn adds a day only once', () {
    final habit = habitDoneOn([])
      ..checkIn(DateTime(2026, 11, 19, 8))
      ..checkIn(DateTime(2026, 11, 19, 20));
    expect(habit.checkIns, [DateTime(2026, 11, 19)]);
  });
}
