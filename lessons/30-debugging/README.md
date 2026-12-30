# 30 Debugging with breakpoints

中文：[README.zh.md](README.zh.md)

<!-- video -->
**Video**: [Bilibili](https://www.bilibili.com/video/BV1zU21zFEBi) · [YouTube](https://youtu.be/71bREUFwt_g)
<!-- /video -->

**Code**: [start](start) | [final](final)

## Goals

- Reproduce a problem first, with temporary data if needed
- See how the program really runs with breakpoints, stepping and the variables panel
- Use conditional breakpoints, and find the failing code in an error's stack trace

This lesson's starting code has a planted bug: when a streak crosses the start of a month, it's counted wrong. We find it and fix it with the debugger.

## 1 Spotting the problem

A user reports: after many days in a row, the streak is wrong. Step one is to reproduce it.

In `load()` in `lib/state/habit_store.dart`, just before `_loaded = true;`, add a few temporary lines that give the first habit 28 days in a row up to today:

```dart
// TEMP: 28 days in a row, to reproduce the bug.
for (var i = 0; i < 28; i++) {
  _habits.first.checkIn(DateTime.now().subtract(Duration(days: i)));
}
```

Hot restart. It should say 28, but it shows 22, which is today's date (taking November 22 as an example). That's a clue. If you practise after the 22nd, use a larger number so the days reach back into last month.

<!-- img: wrong-streak.png — shows 22 day streak, should be 28 -->

## 2 Setting a breakpoint

Click left of a line number and a red dot appears: that's a breakpoint. When the program reaches that line it stops, and you can see every variable's current value. When KXBuild runs the app, the debugger is already attached, so it just works.

In `streak()` in `lib/models/habit.dart`, set a breakpoint on `var count = 0;`. Open Drink water's detail page on the phone; the program stops at the breakpoint, and the variables panel on the left shows `day` and `today`.

<!-- img: breakpoint.png — stopped at the breakpoint, variables panel on the left -->

## 3 Stepping and inspecting variables

The starting code's `streak()` looks like this:

```dart
/// Days in a row up to [today]. Today counts once it is checked in.
int streak(DateTime today) {
  var day = DateUtils.dateOnly(today);
  if (!isDoneOn(day)) day = DateUtils.addDaysToDate(day, -1);
  var count = 0;
  for (var date = day.day; date >= 1; date--) {
    if (!isDoneOn(DateTime(day.year, day.month, date))) break;
    count++;
  }
  return count;
}
```

Press F10 to step over, one line at a time. Inside the loop, hover over `date`: it's 22 now, and drops by one each round.

Stepping every round is slow. Put the cursor on the first line inside the loop, run `Debug: Add Conditional Breakpoint...` from the Command Palette, and enter `date == 1`. A conditional breakpoint stops only when the condition is true. Press F5 to continue, and it stops right at the round where `date` is 1. `count` is 21 there, and this last round makes it 22.

Found it: the loop condition `date >= 1` stops at the 1st of this month and never looks at last month.

The fix is to stop counting by day of the month and walk back one day at a time until a day isn't checked in:

```dart
int streak(DateTime today) {
  var day = DateUtils.dateOnly(today);
  if (!isDoneOn(day)) day = DateUtils.addDaysToDate(day, -1);
  var count = 0;
  while (isDoneOn(day)) {
    count++;
    day = DateUtils.addDaysToDate(day, -1);
  }
  return count;
}
```

Press F9 to clear the breakpoint and hot restart: 28 days. Finally, **delete the temporary lines in `habit_store.dart`**.

## 4 Reading errors

When the app crashes, the screen turns red and the terminal prints a long stack trace. How to read it:

- Read the first line first: what kind of error it is
- In the stack, find the first line that points into `lib/`: that's your code
- Click it to jump to the failing line
- Still lost? Give AI the exact error text together with that code

<!-- img: red-screen.png — the red error screen and the stack trace in the terminal -->

## Summary

- Reproduce the problem first, with temporary data if needed (delete it afterwards)
- Breakpoints, stepping and the variables panel show how the program really runs
- Conditional breakpoints stop only at the moment you care about

## Key terms

| 中文 | English |
|---|---|
| 断点 | breakpoint |
| 单步执行 | step over |
| 条件断点 | conditional breakpoint |
| 堆栈 | stack trace |

## Ask AI

> The streak is wrong when check-ins cross into a new month. Here is the streak function and how to reproduce it; please find the cause and fix it.

## Exercises

1. Use the conditional breakpoint `name == 'Read 20 pages'` to stop only when that habit's streak is computed.
