# 25 网络请求：每日一句

English: [README.md](README.md)

<!-- video -->
**视频**：[Bilibili](https://www.bilibili.com/video/BV1592nzSE6d) · [YouTube](https://youtu.be/X8XR66mESBA)
<!-- /video -->

**代码**：起点 [start](start) ｜ 完成 [final](final)

## 本课目标

- 会用 http 包发 GET 请求，检查状态码
- 会把返回的 JSON 数组解析成 Dart 对象列表
- 会在 Widget 里异步加载数据并显示

## 1 数据从哪来

每日一句的数据在这个地址：

```text
https://www.kxbuild.net/static/tutorial/quotes.json
```

它是一个 JSON 数组，每条有 `text`、`zh`（中文译文）和 `author`。这是给教程用的练习数据，免费、不用注册。正式的 App 要用自己能控制的服务，免得哪天地址变了 App 就坏了。

```json
[
  {"id": 1, "text": "Small steps every day add up to big changes.", "zh": "每天一小步，积累成大改变。", "author": "KXBuild"}
]
```

## 2 发请求

先装 http 包：

```powershell
flutter pub add http
```

新建 `lib/services/quote_service.dart`。`http.get` 发一个 HTTP 请求（HTTP request），等到响应后，**先看状态码（status code）**：200 才表示成功。

```dart
// Practice data for tutorials, served by kxbuild.net.
const quotesUrl = 'https://www.kxbuild.net/static/tutorial/quotes.json';

/// Downloads all quotes and picks one for today: the same one all day long.
Future<Quote> fetchQuoteOfTheDay() async {
  final response = await http.get(Uri.parse(quotesUrl));
  if (response.statusCode != 200) {
    throw Exception('Could not load quotes (${response.statusCode})');
  }
```

## 3 解析 JSON

先建一个模型 `lib/models/quote.dart`，和上一课的 `Habit.fromJson` 写法一样：

```dart
class Quote {
  const Quote({required this.text, required this.author, this.zh});

  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
    text: json['text'] as String,
    author: json['author'] as String,
    zh: json['zh'] as String?,
  );

  final String text;
  final String author;

  /// The Chinese translation, if there is one.
  final String? zh;
}
```

回到 `fetchQuoteOfTheDay`，`jsonDecode` 把响应文字变成列表，再逐个转成 `Quote`。用“今年第几天”对总数取余，同一天总是同一句：

```dart
  final list = jsonDecode(response.body) as List;
  final quotes = [
    for (final item in list) Quote.fromJson(item as Map<String, dynamic>),
  ];
  final today = DateTime.now();
  final dayOfYear = today.difference(DateTime(today.year)).inDays;
  return quotes[dayOfYear % quotes.length];
}
```

**易错点**：不检查状态码，服务器出错时也会去解析；JSON 字段名拼错，运行时会报 `type 'Null' is not a subtype of type 'String'`。

## 4 显示在首页

新建 `lib/widgets/quote_card.dart`，它是一个 StatefulWidget。在 `initState` 里开始加载，拿到结果再 `setState`。`mounted` 检查页面还在不在，请求回来时页面可能已经关了：

```dart
class _QuoteCardState extends State<QuoteCard> {
  Quote? _quote;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final quote = await fetchQuoteOfTheDay();
      if (mounted) setState(() => _quote = quote);
    } catch (error) {
      debugPrint('Quote failed: $error');
    }
  }
```

还没拿到数据时什么也不显示，拿到后显示一张卡片（卡片的样式代码在 [final](final/lib/widgets/quote_card.dart) 里）：

```dart
final quote = _quote;
if (quote == null) return const SizedBox.shrink();
```

首页把它放在最上面。为了让 `build` 方法不太长，原来的列表部分抽成了一个私有的 `_HabitList` Widget：

```dart
body: Column(
  children: [
    const QuoteCard(),
    Expanded(
      child: !store.loaded
          ? const Center(child: CircularProgressIndicator())
          : habits.isEmpty
          ? const EmptyState()
          : _HabitList(
              habits: habits,
              done: store.doneOn(DateTime.now()),
            ),
    ),
  ],
),
```

保存后首页顶部就出现了今天的一句。有的手机第一次联网会弹出授权，点“允许”即可。

<!-- img: quote-card.png — 首页顶部的每日一句卡片 -->

## 小结

- `http.get` 发请求，先检查状态码
- `jsonDecode` 解析，再逐个转成对象
- 在 `initState` 里异步加载，拿到结果再 `setState`

## 本课术语

| 中文 | English |
|---|---|
| HTTP 请求 | HTTP request |
| 状态码 | status code |
| JSON 解析 | JSON parsing |
| initState | initState |

## 让 AI 来做

> 用 http 包请求 quotes.json，把 JSON 数组解析成 Quote 列表，按今年第几天取一句，显示在首页顶部的卡片里。

## 课后练习

1. 给首页加下拉刷新（RefreshIndicator），下拉时随机换一句。
