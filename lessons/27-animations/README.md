# 27 Implicit animations

中文：[README.zh.md](README.zh.md)

<!-- video -->
**Video**: [Bilibili](https://www.bilibili.com/video/BV1782yzWE9D) · [YouTube](https://youtu.be/jOtPzVSfpQA)
<!-- /video -->

**Code**: [start](start) | [final](final)

## Goals

- Understand implicit animations: give the end value, and the transition fills itself in
- Animate the check-in icon with AnimatedSwitcher, and know what the key is for
- Grow the progress bar smoothly with TweenAnimationBuilder, and fly the icon between pages with Hero

## 1 Implicit animations

With a normal widget, the UI jumps as soon as a value changes. With an implicit animation widget, the in-between frames are filled in for you. Most of them start with `Animated`, like `AnimatedContainer` and `AnimatedOpacity`. You don't manage each frame; you just give the end value.

## 2 Check-in animation

In `lib/widgets/habit_tile.dart`, wrap the check-in button's icon in an `AnimatedSwitcher`. When the icon changes, the old one shrinks away and the new one grows in:

```dart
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
```

**Common mistake**: `AnimatedSwitcher` uses the `key` to tell whether its child changed. Both states are an `Icon`, so without `key: ValueKey(done)` it thinks nothing changed and doesn't animate.

<!-- img: checkin-animation.png — the check mark grows in on check-in -->

## 3 A smoothly growing progress bar

The progress bar in `TodayHeader` used to jump after a check-in. Wrapped in `TweenAnimationBuilder`, the value moves smoothly from old to new:

```dart
TweenAnimationBuilder<double>(
  tween: Tween(end: total == 0 ? 0 : done / total),
  duration: const Duration(milliseconds: 400),
  curve: Curves.easeOut,
  builder: (context, value, _) =>
      LinearProgressIndicator(value: value),
),
```

The `Tween` only gets an `end`; it starts from the current value. The `curve` sets the pace: `easeOut` starts fast and slows down.

## 4 Hero animation

When a habit opens the edit page, let its icon fly from the list onto the new page. Put a `Hero` on each page and pair them with the same `tag`. In the list:

```dart
leading: Hero(tag: 'habit-icon-${habit.id}', child: Icon(habit.icon)),
```

At the top of the edit page (`lib/pages/add_habit_page.dart`), shown only when editing an existing habit:

```dart
if (widget.habit case final habit?)
  Center(
    child: Hero(
      tag: 'habit-icon-${habit.id}',
      child: Icon(
        habitIcons[_iconKey],
        size: 64,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  ),
```

`if (widget.habit case final habit?)` means: when `widget.habit` isn't null, call it `habit` in what follows.

<!-- img: hero.png — the icon flies from the list to the edit page -->

## Summary

- Implicit animations: give the end value, the transition fills itself in
- `AnimatedSwitcher` uses the `key` to tell whether its child changed
- `TweenAnimationBuilder` moves a value smoothly; `Hero` flies between pages using the same `tag`

## Key terms

| 中文 | English |
|---|---|
| 隐式动画 | implicit animation |
| AnimatedSwitcher | AnimatedSwitcher |
| 补间 | tween |
| 曲线 | curve |
| Hero | Hero |

## Ask AI

> Make the check-in icon scale between states with AnimatedSwitcher, keyed by the check-in state; grow the progress bar smoothly with TweenAnimationBuilder.

## Exercises

1. When every habit is checked in today, fade in an "All done!" line in TodayHeader with AnimatedOpacity.
