# 25 Networking: quote of the day

中文：[README.zh.md](README.zh.md)

<!-- video -->
**Video**: [Bilibili](https://www.bilibili.com/video/BV1592nzSE6d) · [YouTube](https://youtu.be/X8XR66mESBA)
<!-- /video -->

**Code**: [start](start) | [final](final)

## Goals

- Send a GET request with the http package and check the status code
- Parse the returned JSON array into a list of Dart objects
- Load data asynchronously in a widget and show it

## 1 Where the data comes from

The quotes live at:

```text
https://www.kxbuild.net/static/tutorial/quotes.json
```

It's a JSON array; each item has `text`, `zh` (a Chinese translation) and `author`. It's free practice data for tutorials, no sign-up needed. A real app should use a service it controls, so it doesn't break the day an address changes.

```json
[
  {"id": 1, "text": "Small steps every day add up to big changes.", "zh": "每天一小步，积累成大改变。", "author": "KXBuild"}
]
```

## 2 Sending the request

Install the http package first:

```powershell
flutter pub add http
```

Create `lib/services/quote_service.dart`. `http.get` sends an HTTP request; once the response arrives, **check the status code first**: only 200 means success.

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

## 3 Parsing the JSON

First a model, `lib/models/quote.dart`, written like last lesson's `Habit.fromJson`:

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

Back in `fetchQuoteOfTheDay`, `jsonDecode` turns the response text into a list, and each item becomes a `Quote`. The day of the year modulo the count gives the same quote all day:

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

**Common mistakes**: without the status check, a server error still gets parsed; a misspelled JSON field fails at run time with `type 'Null' is not a subtype of type 'String'`.

## 4 Showing it on the home page

Create `lib/widgets/quote_card.dart`, a StatefulWidget. It starts loading in `initState` and calls `setState` once the result arrives. `mounted` checks the page is still there, since it may have closed while the request was running:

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

Until the data arrives it shows nothing; then it shows a card (the card's styling is in [final](final/lib/widgets/quote_card.dart)):

```dart
final quote = _quote;
if (quote == null) return const SizedBox.shrink();
```

The home page puts it at the top. To keep `build` short, the list part moves into a private `_HabitList` widget:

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

Save, and today's quote appears at the top of the home page. Some phones ask for network access the first time; tap Allow.

<!-- img: quote-card.png — the quote card at the top of the home page -->

## Summary

- `http.get` sends the request; check the status code first
- `jsonDecode` parses it, then convert each item to an object
- Load asynchronously in `initState`, then `setState` with the result

## Key terms

| 中文 | English |
|---|---|
| HTTP 请求 | HTTP request |
| 状态码 | status code |
| JSON 解析 | JSON parsing |
| initState | initState |

## Ask AI

> Use the http package to fetch quotes.json, parse the JSON array into a list of Quote, pick one by the day of the year, and show it in a card at the top of the home page.

## Exercises

1. Add pull to refresh (RefreshIndicator) to the home page that shows a random quote.
