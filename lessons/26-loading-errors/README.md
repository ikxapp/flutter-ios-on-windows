# 26 Loading and error states

中文：[README.zh.md](README.zh.md)

<!-- video -->
**Video**: [Bilibili](https://www.bilibili.com/video/BV1Cx2NzXEhK) · [YouTube](https://youtu.be/nh5T9rEppN8)
<!-- /video -->

**Code**: [start](start) | [final](final)

## Goals

- Know a network request is loading, failed or done, and each state needs its own UI
- Use FutureBuilder to show different content based on the snapshot
- Add a timeout and a retry, and know why a Future must not be created in build

Last lesson's quote shows nothing while the network is slow, and nothing without a network, so the user can't tell what's going on. This lesson covers both cases.

## 1 FutureBuilder

`FutureBuilder` watches a Future and rebuilds whenever its state changes. The `snapshot` passed to `builder` is the Future's state and result at that moment.

In `lib/widgets/quote_card.dart`, the State no longer holds a `Quote` but a `Future<Quote>`:

```dart
// Created once here, not in build: every rebuild would download again.
late Future<Quote> _quote = _fetch();

Future<Quote> _fetch() =>
    fetchQuoteOfTheDay().timeout(const Duration(seconds: 10));
```

`timeout` treats "no answer within 10 seconds" as an error, so it doesn't spin forever.

**Common mistake**: writing `future: fetchQuoteOfTheDay()` in `build` downloads again on every rebuild. Create the Future once, in the State.

## 2 Loading

Put a `FutureBuilder` in the card. Until `connectionState` is `done`, show a small spinner:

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

<!-- img: quote-loading.png — the small spinner in the card -->

## 3 Errors and retry

`snapshot.hasError` means it failed: show a message and a Retry button. On success, `snapshot.requireData` gives the result:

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

Retrying means creating a new Future inside `setState`; `FutureBuilder` starts over from "loading":

```dart
void _retry() {
  setState(() {
    _quote = _fetch();
  });
}
```

**Common mistake**: use braces inside `setState`. With `setState(() => _quote = _fetch())` the arrow function returns the Future to `setState`, and in debug mode tapping Retry throws "setState() callback argument returned a Future".

To see the error state, break the address in `quote_service.dart` for a moment (`quotes.json` to `quotes.jsonx`), save, and hot restart. Put the address back, save, tap Retry, and the quote is back. Airplane mode is not a good way to test this: going offline can drop the debug connection too.

<!-- img: quote-error.png — the offline message and the Retry button -->

## Summary

- A network request is loading, failed or done
- `FutureBuilder` shows a different UI for each `snapshot`
- Create the Future once; on retry, create a new one inside `setState`

## Key terms

| 中文 | English |
|---|---|
| FutureBuilder | FutureBuilder |
| 快照 | snapshot |
| 超时 | timeout |
| 重试 | retry |

## Ask AI

> Turn QuoteCard into a FutureBuilder: a small spinner while loading, a message and a Retry button on error, and the Future created only once in the State.

## Exercises

1. Save the last quote that loaded (shared_preferences) and show it first when offline.
