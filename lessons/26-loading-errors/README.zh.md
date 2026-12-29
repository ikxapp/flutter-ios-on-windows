# 26 加载中与出错状态

English: [README.md](README.md)

<!-- video -->
**视频**：[Bilibili](https://www.bilibili.com/video/BV1Cx2NzXEhK) · [YouTube](https://youtu.be/nh5T9rEppN8)
<!-- /video -->

**代码**：起点 [start](start) ｜ 完成 [final](final)

## 本课目标

- 知道网络请求有加载中、出错、成功三种状态，每种都要有界面
- 会用 FutureBuilder 根据 snapshot 显示不同的内容
- 会加超时和重试，知道 Future 为什么不能在 build 里创建

上一课的每日一句，网络慢的时候什么都不显示，没网的时候也什么都不显示，用户不知道发生了什么。这一课把这两种情况补上。

## 1 FutureBuilder

`FutureBuilder` 盯着一个 Future，Future 的状态一变，它就重新 build。`builder` 拿到的 `snapshot`（快照）是这一刻 Future 的状态和结果。

在 `lib/widgets/quote_card.dart` 里，State 不再自己存 `Quote`，而是存一个 `Future<Quote>`：

```dart
// Created once here, not in build: every rebuild would download again.
late Future<Quote> _quote = _fetch();

Future<Quote> _fetch() =>
    fetchQuoteOfTheDay().timeout(const Duration(seconds: 10));
```

`timeout` 是超时：10 秒还没回来就当作出错，免得一直转圈。

**易错点**：如果在 `build` 里写 `future: fetchQuoteOfTheDay()`，每次重建都会重新下载一遍。Future 要在 State 里只创建一次。

## 2 加载中

卡片里放一个 `FutureBuilder`。`connectionState` 还没到 `done`，就显示一个小转圈：

```dart
child: FutureBuilder<Quote>(
  future: _quote,
  builder: (context, snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(
        child: SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
```

<!-- img: quote-loading.png — 卡片里的小转圈 -->

## 3 出错与重试

`snapshot.hasError` 表示出错了，显示一行提示和一个 Retry 按钮。成功时用 `snapshot.requireData` 取出结果：

```dart
    if (snapshot.hasError) {
      return Row(
        children: [
          const Icon(Icons.cloud_off),
          const SizedBox(width: 12),
          const Expanded(child: Text("Couldn't load today's quote.")),
          TextButton(onPressed: _retry, child: const Text('Retry')),
        ],
      );
    }
    final quote = snapshot.requireData;
```

重试（retry）就是在 `setState` 里重新创建一个 Future，`FutureBuilder` 会从“加载中”重新开始：

```dart
void _retry() {
  setState(() {
    _quote = _fetch();
  });
}
```

**易错点**：`setState` 里要用花括号。写成 `setState(() => _quote = _fetch())`，箭头函数会把 Future 返回给 `setState`，调试时一点 Retry 就报错 “setState() callback argument returned a Future”。

想看出错的样子，把 `quote_service.dart` 里的地址临时改错（`quotes.json` 改成 `quotes.jsonx`），保存后热重启；再把地址改回来，保存，点 Retry，名言又出来了。不用飞行模式，是因为断网可能会连调试连接一起断掉。

<!-- img: quote-error.png — 断网时的提示和 Retry 按钮 -->

## 小结

- 网络请求有加载中、出错、成功三种状态
- `FutureBuilder` 按 `snapshot` 显示不同界面
- Future 只创建一次，重试时在 `setState` 里重新创建

## 本课术语

| 中文 | English |
|---|---|
| FutureBuilder | FutureBuilder |
| 快照 | snapshot |
| 超时 | timeout |
| 重试 | retry |

## 让 AI 来做

> 把 QuoteCard 改成 FutureBuilder：加载中显示小转圈，出错显示提示和 Retry 按钮，Future 只在 State 里创建一次。

## 课后练习

1. 把上次成功取到的名言存到本地（shared_preferences），断网时先显示它。
