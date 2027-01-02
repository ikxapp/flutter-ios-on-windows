# 34 Performance: const and rebuilds

中文：[README.zh.md](README.zh.md)

<!-- video -->
**Video**: [Bilibili](https://www.bilibili.com/video/BV15smGzhEmG) · [YouTube](https://youtu.be/CT09d6RlPVU)
<!-- /video -->

**Code**: [start](start) | [final](final)

## Goals

- Know what a rebuild is, and measure before optimizing
- Understand why const skips rebuilds, and turn on the prefer_const hints
- Listen only to the values you need with `context.select`

## 1 What a rebuild is

When state changes, Flutter calls `build` again on the affected widgets: a rebuild. `build` is fast, but lots of unnecessary rebuilds can still make an app stutter.

Measure before optimizing. Temporarily add a `debugPrint` at the start of `build` in `TodayHeader` and `HabitTile`, then check in and rename habits on the phone; the terminal shows who rebuilds and how often. Delete those `debugPrint`s when you're done.

## 2 What const does

A widget created with a const constructor is fixed at compile time, so Flutter skips it when rebuilding the parent. HabitDaily's code already has every `const` it can; if one is missing, these hints make the editor point it out. Add them under `rules` in `analysis_options.yaml`:

```yaml
    # Hints for widgets that could be const: Flutter can skip rebuilding them.
    prefer_const_constructors: true
    prefer_const_declarations: true
    prefer_const_literals_to_create_immutables: true
```

Try it: delete the `const` before `Icon(Icons.settings)` in the home page's settings button, and a hint appears right away; put it back and it's gone.

## 3 Splitting widgets

So why can't `TodayHeader` be `const`? Because the counts come in as parameters from the home page:

```dart
TodayHeader(done: done, total: habits.length),
```

Parameters passed down from the parent mean it rebuilds whenever the parent does. The fix: let it read the data from Provider itself, so the parent can write it as `const`. Then use `select` to care only about the two values it needs.

## 4 Listening precisely

`TodayHeader` drops its parameters and reads with `context.select`. It rebuilds only when the selected value changes; we need two numbers, so they come back together as a Dart 3 record `(int, int)`:

```dart
const TodayHeader({super.key});

@override
Widget build(BuildContext context) {
  // Rebuild only when these two numbers change, not on every store change.
  final (done, total) = context.select<HabitStore, (int, int)>(
    (store) => (store.doneOn(DateTime.now()), store.habits.length),
  );
```

Save now and the console says `No named parameter with the name 'done'`. That is expected: the home page still passes the old parameters. Delete the `done` parameter of `_HabitList`, and write `const`:

```dart
const TodayHeader(),
```

Count the rebuilds again: renaming a habit makes HabitStore notify, but the counts don't change, so `TodayHeader` no longer rebuilds.

<!-- img: rebuild-count.png — TodayHeader's rebuild count before and after renaming -->

## Summary

- Measure before optimizing: count rebuilds with `debugPrint`
- Use const wherever you can, so Flutter skips those widgets; turn on the prefer_const hints
- Listen only to the values you need with `context.select`

## Key terms

| 中文 | English |
|---|---|
| 重建 | rebuild |
| const 构造函数 | const constructor |
| 精确监听 | select |
| 记录 | record |

## Ask AI

> Make TodayHeader use context.select to listen only to the done count and the total, change the home page to const TodayHeader(), and turn on the prefer_const hints.

## Exercises

1. Use select in HabitTile too, so it rebuilds only when its own habit changes.
