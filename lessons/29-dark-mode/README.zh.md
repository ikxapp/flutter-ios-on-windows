# 29 深色模式与屏幕适配

English: [README.md](README.md)

<!-- video -->
**视频**：[Bilibili](https://www.bilibili.com/video/BV1c121zAEqE) · [YouTube](https://youtu.be/SyTu3QHQjzE)
<!-- /video -->

**代码**：起点 [start](start) ｜ 完成 [final](final)

## 本课目标

- 让 App 跟随系统切换深色模式（dark mode）
- 用 SafeArea 避开刘海和横屏时的两侧
- 应对系统大字体，屏幕变宽时换成两列布局

## 1 深色模式

`buildTheme` 加一个 `brightness` 参数，同一个种子色生成浅色和深色两套配色：

```dart
ThemeData buildTheme(Brightness brightness) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
  );
```

`MaterialApp` 里 `theme` 和 `darkTheme` 各一份，`themeMode: ThemeMode.system` 表示跟随系统：

```dart
theme: buildTheme(Brightness.light),
darkTheme: buildTheme(Brightness.dark),
themeMode: ThemeMode.system,
```

在手机控制中心切到深色模式，App 跟着变了。但每日一句卡片和月历的空格子还是白的，因为第 25、28 课写死了 `Colors.white`。把卡片的 `color: Colors.white` 删掉（用主题默认的卡片颜色），月历空格子改成从主题取：

```dart
color: done ? colors.primary : colors.surfaceContainerHighest,
```

**易错点**：写死的颜色在深色模式下最容易露馅。这也是第 21 课说“颜色从主题取”的原因。

<!-- img: dark-mode.png — 深色模式下的首页 -->

## 2 安全区

iPhone 有刘海、灵动岛和底部横条，横屏时它们跑到两侧。安全区（safe area）就是避开这些位置的区域，`SafeArea` 会给内容留出空间。有 AppBar 的页面顶部已经避开了，横屏时两侧还要靠它。首页的 body 包一层：

```dart
body: SafeArea(
  child: Column(
    children: [
      const QuoteCard(),
```

## 3 大字体

有些用户在系统设置里把字调得很大。月历格子大小是固定的，数字太大就放不下。用 `FittedBox` 包住数字，放不下时自动缩小：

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

## 4 按宽度换布局

`LayoutBuilder` 能拿到父级给的布局约束（layout constraints），按可用宽度决定怎么排，这就是自适应布局（adaptive layout）。iPhone 横过来时宽度超过 600，就用两列网格：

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

列表和网格用的是同一个 `_buildItem`（就是原来那段 Dismissible + HabitTile），抽成方法后两边都能用。

<!-- img: landscape.png — 横屏时两列显示 -->

## 小结

- `theme` 和 `darkTheme` 各一份，`themeMode` 跟随系统
- 不写死颜色，深色模式才不出错
- `SafeArea` 避开刘海，`FittedBox` 应对大字体，`LayoutBuilder` 按宽度换布局

## 本课术语

| 中文 | English |
|---|---|
| 深色模式 | dark mode |
| 安全区 | safe area |
| 布局约束 | layout constraints |
| 自适应布局 | adaptive layout |

## 让 AI 来做

> 给 App 加 darkTheme 并跟随系统，去掉写死的白色；首页用 LayoutBuilder，宽度超过 600 时改成两列网格。

## 课后练习

1. 在设置页加“浅色 / 深色 / 跟随系统”三选一，存到 shared_preferences。
