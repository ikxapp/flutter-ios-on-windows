# 33 自动化测试

English: [README.md](README.md)

<!-- video -->
**视频**：[Bilibili](https://www.bilibili.com/video/BV1SEmVzWEEX) · [YouTube](https://youtu.be/etZr3kqHPas)
<!-- /video -->

**代码**：起点 [start](start) ｜ 完成 [final](final)

## 本课目标

- 分清单元测试和 Widget 测试
- 读懂已有的 Widget 测试，会给 Habit 写单元测试
- 会用 `flutter test` 运行测试，看懂失败时的输出

## 1 为什么要测试

每次改代码都在手机上点一遍，既慢又容易漏。自动化测试把“该是什么样”写成代码，改完一条命令全跑一遍，坏了马上知道。

- 单元测试（unit test）：测一个函数、一个类，最快
- Widget 测试（widget test）：把界面跑起来，模拟点按，检查显示

## 2 读懂 Widget 测试

其实 HabitDaily 从第 16 课起就有 Widget 测试了，在 `test/widget_test.dart`。`pumpApp` 用假的本地存储放进三个习惯，再把 App 跑起来：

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

一个测试用例（test case）就是一个 `testWidgets`：找到加号点一下，输入名字，点 Save，再用断言（assertion）`expect` 检查新习惯出现了：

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

`pumpAndSettle` 等所有动画和跳转结束；`find` 按文字、图标、类型找 Widget。

## 3 单元测试

连续天数是最容易算错的地方（第 30 课就踩过坑），给它写单元测试。新建 `test/habit_test.dart`，先写一个造测试数据的小函数：

```dart
Habit habitDoneOn(List<DateTime> days) => Habit(
  id: 'test',
  name: 'Test',
  iconKey: 'water',
  createdAt: DateTime(2026, 1, 1),
  checkIns: days,
);
```

`group` 把相关的测试归在一起。日期都写死，测试才不会因为哪天运行而结果不同：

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

最后一个就是第 30 课那个跨月的 bug。完整的 7 个用例（还有“今天已打卡”“昨天的连续天数”“isDoneOn 忽略时间”“同一天只打一次卡”）见 [habit_test.dart](final/test/habit_test.dart)。

## 4 运行与失败

在终端运行：

```powershell
flutter test
```

看到 `All tests passed!` 就是全部通过。为了看看失败长什么样，临时把 `streak` 改回第 30 课的错误写法再运行：跨月那个用例失败，输出里写着期望（Expected）是 4、实际（Actual）是 2，一眼就知道错在哪。看完记得改回来。

<!-- img: test-failed.png — 跨月用例失败时的 Expected 和 Actual -->

## 小结

- 单元测试测函数和类，Widget 测试测界面
- `test`、`expect` 写断言，`group` 归类
- `flutter test` 一条命令全跑，失败了就看期望和实际

## 本课术语

| 中文 | English |
|---|---|
| 单元测试 | unit test |
| Widget 测试 | widget test |
| 断言 | assertion |
| 测试用例 | test case |

## 让 AI 来做

> 给 Habit 类的 streak 写单元测试，覆盖没打卡、今天已打卡、中间断了一天、跨月这几种情况。

## 课后练习

1. 给 toJson / fromJson 写一个往返测试：存进去再读出来，内容不变。
