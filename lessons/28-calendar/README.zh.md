# 28 画一个打卡日历

English: [README.md](README.md)

<!-- video -->
**视频**：[Bilibili](https://www.bilibili.com/video/BV1SN2yz6ER8) · [YouTube](https://youtu.be/n10kjM_fN1w)
<!-- /video -->

**代码**：起点 [start](start) ｜ 完成 [final](final)

## 本课目标

- 给每个习惯做一个详情页
- 会用 GridView 排出从星期一开始的月历
- 会用 CustomPaint 自己画一个完成率圆环

## 1 详情页

点一个习惯，以前直接进编辑页，现在先进详情页，编辑放到详情页右上角。`HabitTile` 的点按改成：

```dart
onTap: () => Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => HabitDetailPage(habit: habit)),
),
```

详情页 `lib/pages/habit_detail_page.dart` 用的都是学过的东西：AppBar 上的编辑按钮、第 27 课的 Hero 图标、一个圆环、一个月历。下面是页面主体：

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

圆环要的完成率，在 `Habit` 里加一个方法算出来：本月到今天为止，打卡天数占多少：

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

## 2 排出月历

月历一行 7 天，从星期一开始。1 号前面要空几格？`DateTime.weekday` 星期一是 1、星期日是 7，所以：

- 空格数 = 1 号的 weekday − 1
- 格子总数 = 空格数 + 本月天数

<!-- img: month-offset.png — 1 号前补空格的示意 -->

`lib/widgets/month_calendar.dart` 里，`GridView.builder` 排成 7 列。月历放在 ListView 里，所以用 `shrinkWrap` 让它只占需要的高度，并关掉它自己的滚动：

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

每个格子是一个圆：打过卡就填满主色，今天再加一圈描边（完整代码见 [final](final/lib/widgets/month_calendar.dart)）。

**易错点**：`weekday` 从星期一 = 1 开始，忘了减 1，整个月历会错一格。

## 3 画圆环

Flutter 自带 `CircularProgressIndicator`，不过这次我们自己画一个圆环，样式完全自己定。自定义绘制（CustomPaint）提供一块画布（canvas），`CustomPainter` 负责在上面画。`lib/widgets/progress_ring.dart` 里：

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

先画一整圈浅色的底，再从顶部画一段弧。角度用弧度（radian）：`-pi / 2` 是正上方，`2 * pi` 是一整圈。`shouldRepaint` 只在数据变了时返回 true，免得每次都重画。

`ProgressRing` 把画笔放进 `CustomPaint`，中间再叠一行百分比文字：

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

<!-- img: detail-page.png — 详情页：圆环和月历 -->

## 小结

- `GridView.builder` 排 7 列，1 号前补 weekday − 1 个空格
- `CustomPaint` 给画布，`CustomPainter` 用 `Canvas` 作画
- `shouldRepaint` 只在数据变化时重画

## 本课术语

| 中文 | English |
|---|---|
| 网格 | GridView |
| 自定义绘制 | CustomPaint |
| 画布 | canvas |
| 弧度 | radian |

## 让 AI 来做

> 用 GridView.builder 做一个从星期一开始的 7 列月历，1 号前补空格；再用 CustomPainter 画一个从顶部开始的圆环进度。

## 课后练习

1. 在月份标题两边加左右箭头，切换上个月、下个月。
