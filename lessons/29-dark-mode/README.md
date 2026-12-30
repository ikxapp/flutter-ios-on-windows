# 29 Dark mode and adaptive layout

中文：[README.zh.md](README.zh.md)

<!-- video -->
**Video**: [Bilibili](https://www.bilibili.com/video/BV1c121zAEqE) · [YouTube](https://youtu.be/SyTu3QHQjzE)
<!-- /video -->

**Code**: [start](start) | [final](final)

## Goals

- Follow the system's dark mode
- Keep clear of the notch and, in landscape, the sides, with SafeArea
- Cope with large system text, and switch to two columns on wide screens

## 1 Dark mode

Give `buildTheme` a `brightness` parameter, so the same seed makes a light and a dark color scheme:

```dart
ThemeData buildTheme(Brightness brightness) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
  );
```

`MaterialApp` gets both `theme` and `darkTheme`; `themeMode: ThemeMode.system` follows the system:

```dart
theme: buildTheme(Brightness.light),
darkTheme: buildTheme(Brightness.dark),
themeMode: ThemeMode.system,
```

Switch to dark mode in the phone's Control Center and the app follows. But the quote card and the calendar's empty days stay white, because lessons 25 and 28 hard-coded `Colors.white`. Delete the card's `color: Colors.white` (the theme's card color takes over), and take the calendar color from the theme:

```dart
color: done ? colors.primary : colors.surfaceContainerHighest,
```

**Common mistake**: hard-coded colors are the first thing dark mode exposes. That's why lesson 21 said to take colors from the theme.

<!-- img: dark-mode.png — the home page in dark mode -->

## 2 Safe area

iPhones have a notch or Dynamic Island and a home bar; in landscape they're on the sides. The safe area is the part of the screen clear of them, and `SafeArea` keeps content inside it. A page with an AppBar is already clear at the top, but the sides in landscape still need it. Wrap the home page body:

```dart
body: SafeArea(
  child: Column(
    children: [
      const QuoteCard(),
```

## 3 Large text

Some people set very large text in system settings. The calendar cells have a fixed size, so big numbers don't fit. Wrap the number in `FittedBox`, which scales it down when it doesn't fit:

```dart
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
```

## 4 Layout by width

`LayoutBuilder` hands you the layout constraints from the parent, so you can choose a layout by the available width — an adaptive layout. When an iPhone turns sideways the width passes 600, and we switch to a two-column grid:

```dart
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
```

Both the list and the grid use the same `_buildItem` (the earlier Dismissible + HabitTile), pulled out into a method so both can call it.

<!-- img: landscape.png — two columns in landscape -->

## Summary

- One `theme`, one `darkTheme`, and `themeMode` follows the system
- Don't hard-code colors, and dark mode just works
- `SafeArea` avoids the notch, `FittedBox` handles large text, `LayoutBuilder` switches layout by width

## Key terms

| 中文 | English |
|---|---|
| 深色模式 | dark mode |
| 安全区 | safe area |
| 布局约束 | layout constraints |
| 自适应布局 | adaptive layout |

## Ask AI

> Add a darkTheme that follows the system and remove the hard-coded white; on the home page, use LayoutBuilder to switch to a two-column grid when wider than 600.

## Exercises

1. Add a Light / Dark / System choice to the settings page, saved with shared_preferences.
