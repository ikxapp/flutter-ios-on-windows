# 33 Unit and widget tests

中文：[README.zh.md](README.zh.md)

<!-- video -->
**Video**: [Bilibili](https://www.bilibili.com/video/BV1SEmVzWEEX) · [YouTube](https://youtu.be/etZr3kqHPas)
<!-- /video -->

**Code**: [start](start) | [final](final)

## Goals

- Tell unit tests from widget tests
- Read the existing widget test, and write unit tests for Habit
- Run the tests with `flutter test` and read the output when one fails

## 1 Why test

Tapping through the app on the phone after every change is slow and easy to get wrong. Automated tests write "how it should be" as code; after a change, one command runs them all and tells you right away if something broke.

- Unit test: tests one function or class; the fastest
- Widget test: runs the UI, simulates taps, checks what's shown

## 2 Reading the widget test

HabitDaily has actually had widget tests since lesson 16, in `test/widget_test.dart`. `pumpApp` puts three habits in fake local storage and starts the app:

```dart
SharedPreferences.setMockInitialValues({'habits': jsonEncode(habits)});
await tester.pumpWidget(
  ChangeNotifierProvider(
    create: (context) => HabitStore()..load(),
    child: const HabitDailyApp(),
  ),
);
await tester.pumpAndSettle();
```

One test case is one `testWidgets`: tap the plus button, enter a name, tap Save, then check with the assertion `expect` that the new habit appears:

```dart
testWidgets('adding a habit shows it on the home page', (tester) async {
  await pumpApp(tester);

  await tester.tap(find.byIcon(Icons.add));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField), 'Stretch');
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();

  expect(find.text('Stretch'), findsOneWidget);
});
```

`pumpAndSettle` waits until animations and page transitions finish; `find` locates widgets by text, icon or type.

## 3 Unit tests

The streak is the easiest thing to get wrong (lesson 30 proved it), so it gets unit tests. Create `test/habit_test.dart`, starting with a small helper that builds test data:

```dart
Habit habitDoneOn(List<DateTime> days) => Habit(
  id: 'test',
  name: 'Test',
  iconKey: 'water',
  createdAt: DateTime(2026, 1, 1),
  checkIns: days,
);
```

`group` collects related tests. All dates are fixed, so the result doesn't depend on the day you run them:

```dart
group('streak', () {
  final today = DateTime(2026, 11, 19, 21, 30);

  test('is 0 without check-ins', () {
    expect(habitDoneOn([]).streak(today), 0);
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
```

The last one is lesson 30's month-boundary bug. All 7 cases (plus "today is checked in", "yesterday's streak", "isDoneOn ignores the time", "one check-in per day") are in [habit_test.dart](final/test/habit_test.dart).

## 4 Running and failing

Run in the terminal:

```powershell
flutter test
```

`All tests passed!` means everything passed. To see a failure, temporarily put lesson 30's buggy `streak` back and run again: the month-boundary case fails, and the output shows Expected 4, Actual 2, so you can see at a glance what's wrong. Change it back afterwards.

<!-- img: test-failed.png — Expected and Actual when the month-boundary case fails -->

## Summary

- Unit tests test functions and classes; widget tests test the UI
- Write assertions with `test` and `expect`; group them with `group`
- `flutter test` runs everything; when a test fails, compare expected and actual

## Key terms

| 中文 | English |
|---|---|
| 单元测试 | unit test |
| Widget 测试 | widget test |
| 断言 | assertion |
| 测试用例 | test case |

## Ask AI

> Write unit tests for the Habit class's streak covering: no check-ins, today checked in, a missed day in between, and crossing into a new month.

## Exercises

1. Write a round-trip test for toJson / fromJson: save, read back, and the content is unchanged.
