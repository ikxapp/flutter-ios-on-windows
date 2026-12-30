# 30 断点调试与排错

English: [README.md](README.md)

<!-- video -->
**视频**：[Bilibili](https://www.bilibili.com/video/BV1zU21zFEBi) · [YouTube](https://youtu.be/71bREUFwt_g)
<!-- /video -->

**代码**：起点 [start](start) ｜ 完成 [final](final)

## 本课目标

- 会先复现问题，必要时临时造数据
- 会用断点、单步执行和变量面板看清程序怎么走
- 会用条件断点，会从报错的堆栈里找到出错的代码

这一课的起点代码里埋了一个 bug：连续打卡跨过月初时，连续天数算错了。我们用调试工具找到它、修好它。

## 1 发现问题

用户反馈：连续打了好多天卡，连续天数却不对。第一步是把问题复现出来。

在 `lib/state/habit_store.dart` 的 `load()` 里，`_loaded = true;` 前面临时加几行，给第一个习惯补上从今天往前连续 28 天的打卡：

```dart
// TEMP: 28 days in a row, to reproduce the bug.
for (var i = 0; i < 28; i++) {
  _habits.first.checkIn(DateTime.now().subtract(Duration(days: i)));
}
```

热重启。应该显示 28 天，屏幕上却是 22，正好是今天的日期（以 11 月 22 日为例）。这是个线索。你练习的那天如果晚于 22 号，把 28 改大一些，要能数到上个月。

<!-- img: wrong-streak.png — 显示 22 day streak，应该是 28 -->

## 2 下断点

在行号左边点一下，出现红点，就是断点（breakpoint）。程序跑到这一行会停住，这时能看到每个变量此刻的值。用 KXBuild 运行时调试器已经连上了，直接就能用。

在 `lib/models/habit.dart` 的 `streak()` 里，给 `var count = 0;` 那一行下断点。在手机上打开 Drink water 的详情页，程序停在断点处，左边的变量面板里能看到 `day` 和 `today`。

<!-- img: breakpoint.png — 停在断点处，左侧是变量面板 -->

## 3 单步与查看变量

起点代码里的 `streak()` 是这样的：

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

按 F10 单步执行（step over），一次走一行。进了循环，鼠标悬停在 `date` 上，能看到它现在是 22，每转一圈减一。

一圈圈按太慢了。光标放在循环里的第一行，在命令面板运行 `Debug: Add Conditional Breakpoint...`，写 `date == 1`，这就是条件断点（conditional breakpoint）：只有条件成立时才停。按 F5 继续，直接停在 `date` 是 1 的那一圈。这时 `count` 是 21，这一圈再加一，正好 22。

问题找到了：循环条件 `date >= 1`，数到本月 1 号就停了，根本没去上个月。

修法是不再按“几号”数，而是一天天往前推，直到某天没打卡为止：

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

按 F9 取消断点，热重启：显示 28 天。最后别忘了**删掉 `habit_store.dart` 里临时加的那几行**。

## 4 读懂报错

程序崩溃时，屏幕变红，终端里会打印一大段堆栈（stack trace）。怎么读：

- 先看第一行：是什么错
- 再在堆栈里找第一行属于 `lib/` 的文件和行号，那就是你的代码
- 点它就能跳到出错的地方
- 看不懂，就把错误原文和那段代码一起交给 AI

<!-- img: red-screen.png — 红屏报错和终端里的堆栈 -->

## 小结

- 先复现问题，必要时临时造数据（用完删掉）
- 断点 + 单步 + 变量面板，看清程序到底怎么走
- 条件断点，只在需要的那一刻停下

## 本课术语

| 中文 | English |
|---|---|
| 断点 | breakpoint |
| 单步执行 | step over |
| 条件断点 | conditional breakpoint |
| 堆栈 | stack trace |

## 让 AI 来做

> 连续打卡跨月时 streak 算错了，这是 streak 函数的代码和复现步骤，请找出原因并修好。

## 课后练习

1. 用条件断点 `name == 'Read 20 pages'`，只在这个习惯算连续天数时停下。
