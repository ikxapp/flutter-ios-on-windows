# 27 隐式动画

English: [README.md](README.md)

<!-- video -->
**视频**：[Bilibili](https://www.bilibili.com/video/BV1782yzWE9D) · [YouTube](https://youtu.be/jOtPzVSfpQA)
<!-- /video -->

**代码**：起点 [start](start) ｜ 完成 [final](final)

## 本课目标

- 理解隐式动画：只给终点，过渡自动补出来
- 会用 AnimatedSwitcher 给打卡图标加切换动画，知道 key 的作用
- 会用 TweenAnimationBuilder 让进度条平滑增长，用 Hero 让图标在页面间飞过去

## 1 隐式动画

普通 Widget 的值一变，界面立刻跳过去。隐式动画（implicit animation）Widget 的值一变，会自动补出中间的过渡。它们的名字大多以 `Animated` 开头，比如 `AnimatedContainer`、`AnimatedOpacity`。你不用管动画的每一帧，只要告诉它终点。

## 2 打卡动效

在 `lib/widgets/habit_tile.dart` 里，把打卡按钮的图标包进 `AnimatedSwitcher`。图标一换，旧的缩小消失，新的放大出现：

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

**易错点**：`AnimatedSwitcher` 靠 `key` 判断子 Widget 换没换。两个状态都是 `Icon`，如果不加 `key: ValueKey(done)`，它会认为还是同一个，动画就不会播放。

<!-- img: checkin-animation.png — 打卡时对勾放大出现 -->

## 3 进度条平滑增长

`TodayHeader` 里的进度条，原来打卡后是一下子跳过去的。用 `TweenAnimationBuilder` 包起来，数值会从旧值平滑地变到新值：

```dart
TweenAnimationBuilder<double>(
  tween: Tween(end: total == 0 ? 0 : done / total),
  duration: const Duration(milliseconds: 400),
  curve: Curves.easeOut,
  builder: (context, value, _) =>
      LinearProgressIndicator(value: value),
),
```

`Tween` 是补间（tween），只给 `end`，起点就是当前的值。`curve` 是曲线（curve），`easeOut` 是先快后慢。

## 4 Hero 飞行动画

点一个习惯打开编辑页时，让图标从列表里“飞”到新页面上。两个页面各放一个 `Hero`，用相同的 `tag` 配对。列表里：

```dart
leading: Hero(tag: 'habit-icon-${habit.id}', child: Icon(habit.icon)),
```

编辑页顶部（`lib/pages/add_habit_page.dart`），只有编辑已有习惯时才显示：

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

`if (widget.habit case final habit?)` 的意思是：`widget.habit` 不是 null 时，把它叫作 `habit` 用在下面。

<!-- img: hero.png — 图标从列表飞到编辑页 -->

## 小结

- 隐式动画：只给终点，过渡自动补
- `AnimatedSwitcher` 靠 `key` 判断子 Widget 换没换
- `TweenAnimationBuilder` 让数值平滑变化，`Hero` 靠相同的 `tag` 在页面间飞

## 本课术语

| 中文 | English |
|---|---|
| 隐式动画 | implicit animation |
| AnimatedSwitcher | AnimatedSwitcher |
| 补间 | tween |
| 曲线 | curve |
| Hero | Hero |

## 让 AI 来做

> 打卡图标用 AnimatedSwitcher 做缩放切换，图标的 key 用打卡状态；进度条用 TweenAnimationBuilder 平滑增长。

## 课后练习

1. 今天全部打完卡时，在 TodayHeader 里用 AnimatedOpacity 淡入一行 “All done!”。
