# 34 性能优化：const

English: [README.md](README.md)

<!-- video -->
**视频**：[Bilibili](https://www.bilibili.com/video/BV15smGzhEmG) · [YouTube](https://youtu.be/CT09d6RlPVU)
<!-- /video -->

**代码**：起点 [start](start) ｜ 完成 [final](final)

## 本课目标

- 知道什么是重建，会先测量再优化
- 明白 const 为什么能跳过重建，会打开 prefer_const 提示
- 会用 `context.select` 只监听需要的值

## 1 什么是重建

状态一变，Flutter 会重新调用相关 Widget 的 `build`，这叫重建（rebuild）。`build` 很快，但没必要的重建多了也会卡。

优化之前先测量。在 `TodayHeader` 和 `HabitTile` 的 `build` 开头临时加一行 `debugPrint`，然后在手机上打卡、改名字，看终端里打印了几次，就知道谁在重建。测量完记得删掉这些 `debugPrint`。

## 2 const 的作用

用 const 构造函数（const constructor）创建的 Widget 在编译时就定好了，Flutter 重建父级时会直接跳过它。HabitDaily 的代码里该加的 `const` 都已经加了；如果哪里漏了，打开下面这几条提示，编辑器会自动提醒。在 `analysis_options.yaml` 的 `rules` 下加：

```yaml
    # Hints for widgets that could be const: Flutter can skip rebuilding them.
    prefer_const_constructors: true
    prefer_const_declarations: true
    prefer_const_literals_to_create_immutables: true
```

试一下：把首页设置按钮里 `Icon(Icons.settings)` 前面的 `const` 删掉，马上出现提示；加回去，提示消失。

## 3 拆小 Widget

那 `TodayHeader` 为什么加不了 `const`？因为完成数和总数是从首页通过参数传进来的：

```dart
TodayHeader(done: done, total: habits.length),
```

参数从父级传下来，父级一变，它就跟着重建。办法是让它自己从 Provider 里取数据，这样父级就可以写成 `const`。再用 `select` 只关心自己要的那两个值。

## 4 精确监听

`TodayHeader` 去掉参数，改成用 `context.select` 自己取。`select` 返回的值变了才重建；这里一次要两个数，用 Dart 3 的记录（record）`(int, int)` 一起返回：

```dart
const TodayHeader({super.key});

@override
Widget build(BuildContext context) {
  // Rebuild only when these two numbers change, not on every store change.
  final (done, total) = context.select<HabitStore, (int, int)>(
    (store) => (store.doneOn(DateTime.now()), store.habits.length),
  );
```

这时保存，控制台会报错 `No named parameter with the name 'done'`，别慌，是首页还在传旧的参数。删掉 `_HabitList` 的 `done` 参数，再写成 `const`：

```dart
const TodayHeader(),
```

再看重建次数：改一个习惯的名字，HabitStore 通知了变化，但完成数和总数没变，`TodayHeader` 不再重建。

<!-- img: rebuild-count.png — 改名字前后 TodayHeader 的重建次数 -->

## 小结

- 先测量再优化：用 `debugPrint` 数重建
- 能加 const 就加，父级重建时会跳过它；打开 prefer_const 提示
- 用 `context.select` 只监听需要的值

## 本课术语

| 中文 | English |
|---|---|
| 重建 | rebuild |
| const 构造函数 | const constructor |
| 精确监听 | select |
| 记录 | record |

## 让 AI 来做

> 让 TodayHeader 用 context.select 只监听完成数和总数，首页改成 const TodayHeader()，并打开 prefer_const 提示。

## 课后练习

1. 给 HabitTile 也用 select，只在自己这个习惯变化时重建。
