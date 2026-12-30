# 28 Drawing a check-in calendar

中文：[README.zh.md](README.zh.md)

<!-- video -->
**Video**: [Bilibili](https://www.bilibili.com/video/BV1SN2yz6ER8) · [YouTube](https://youtu.be/n10kjM_fN1w)
<!-- /video -->

**Code**: [start](start) | [final](final)

## Goals

- Give each habit a detail page
- Lay out a month calendar starting on Monday with GridView
- Draw a completion ring yourself with CustomPaint

## 1 The detail page

Tapping a habit used to open the edit page; now it opens a detail page, with Edit in its top-right corner. `HabitTile`'s tap becomes:

```dart
onTap: () => Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => HabitDetailPage(habit: habit)),
),
```

The detail page, `lib/pages/habit_detail_page.dart`, uses only things we know: an edit button in the AppBar, lesson 27's Hero icon, a ring and a calendar. Here's the body:

```dart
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
```

The ring needs a completion rate, so `Habit` gets a method for it: the share of this month's days, up to today, that are checked in:

```dart
/// The share of the days of [month], up to [today], that are checked in.
double monthRate(DateTime month, DateTime today) {
  final isThisMonth = month.year == today.year && month.month == today.month;
  final last = isThisMonth
      ? today.day
      : DateUtils.getDaysInMonth(month.year, month.month);
  var done = 0;
  for (var day = 1; day <= last; day++) {
    if (isDoneOn(DateTime(month.year, month.month, day))) done++;
  }
  return done / last;
}
```

## 2 Laying out the month

The calendar has 7 days per row, starting on Monday. How many empty cells before day 1? `DateTime.weekday` is 1 for Monday and 7 for Sunday, so:

- empty cells = weekday of the 1st − 1
- total cells = empty cells + days in the month

<!-- img: month-offset.png — empty cells before day 1 -->

In `lib/widgets/month_calendar.dart`, `GridView.builder` lays out 7 columns. The calendar sits inside a ListView, so `shrinkWrap` keeps it only as tall as needed, and its own scrolling is turned off:

```dart
final days = DateUtils.getDaysInMonth(month.year, month.month);
// DateTime.weekday is 1 for Monday, so a month starting on Monday
// needs no empty cells before day 1.
final offset = DateTime(month.year, month.month).weekday - 1;
```

```dart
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
```

Each cell is a circle: filled with the primary color when checked in, with an outline for today (full code in [final](final/lib/widgets/month_calendar.dart)).

**Common mistake**: `weekday` starts at Monday = 1; forget the minus one and the whole calendar is off by a cell.

## 3 Drawing the ring

Flutter has a built-in `CircularProgressIndicator`, but this time we draw our own ring and control every detail. CustomPaint provides a canvas, and a `CustomPainter` draws on it. In `lib/widgets/progress_ring.dart`:

```dart
@override
void paint(Canvas canvas, Size size) {
  const stroke = 12.0;
  final center = size.center(Offset.zero);
  final radius = size.shortestSide / 2 - stroke / 2;
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = stroke
    ..strokeCap = StrokeCap.round;
  canvas.drawCircle(center, radius, paint..color = trackColor);
  canvas.drawArc(
    Rect.fromCircle(center: center, radius: radius),
    -pi / 2, // start at the top
    2 * pi * value,
    false,
    paint..color = color,
  );
}

@override
bool shouldRepaint(_RingPainter old) =>
    old.value != value || old.color != color || old.trackColor != trackColor;
```

First a full light-colored circle as the track, then an arc from the top. Angles are in radians: `-pi / 2` is straight up, `2 * pi` is a full turn. `shouldRepaint` returns true only when the data changed, so it doesn't redraw every time.

`ProgressRing` puts the painter in a `CustomPaint` with the percentage on top:

```dart
child: CustomPaint(
  painter: _RingPainter(
    value: value,
    color: colors.primary,
    trackColor: colors.surfaceContainerHighest,
  ),
  child: Center(
    child: Text(
      '${(value * 100).round()}%',
      style: Theme.of(context).textTheme.headlineSmall,
    ),
  ),
),
```

<!-- img: detail-page.png — the detail page: ring and calendar -->

## Summary

- `GridView.builder` with 7 columns, padded with weekday − 1 empty cells before day 1
- `CustomPaint` provides the canvas; a `CustomPainter` draws on the `Canvas`
- `shouldRepaint` redraws only when the data changes

## Key terms

| 中文 | English |
|---|---|
| 网格 | GridView |
| 自定义绘制 | CustomPaint |
| 画布 | canvas |
| 弧度 | radian |

## Ask AI

> Build a 7-column month calendar starting on Monday with GridView.builder, with empty cells before day 1; then draw a ring progress starting at the top with a CustomPainter.

## Exercises

1. Add left and right arrows next to the month title to switch to the previous and next month.
