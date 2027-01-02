# 32 Localizing to English and Chinese

中文：[README.zh.md](README.zh.md)

<!-- video -->
**Video**: [Bilibili](https://www.bilibili.com/video/BV1oZmgzFESE) · [YouTube](https://youtu.be/Nd07uTbUkLs)
<!-- /video -->

**Code**: [start](start) | [final](final)

## Goals

- Localize an app with flutter_localizations and ARB files
- Write messages with parameters and plurals
- Know that iOS needs the supported languages declared in Info.plist

## 1 Setup

The idea of localization: one ARB file per language, holding "key → message"; Flutter generates an `AppLocalizations` class from them; code only uses the keys, and at run time the message for the phone's language is picked.

Add the SDK's flutter_localizations to `pubspec.yaml` and turn on code generation:

```yaml
  flutter_localizations:
    sdk: flutter
```

```yaml
flutter:
  generate: true
```

Create `l10n.yaml` in the project root, telling Flutter where the ARB files are and which is the template:

```yaml
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
nullable-getter: false
```

Register the delegates and supported languages in `MaterialApp`:

```dart
localizationsDelegates: const [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
],
supportedLocales: AppLocalizations.supportedLocales,
```

## 2 Writing the messages

`lib/l10n/app_en.arb` is the English template. A plain message is "key: text"; one with parameters uses a placeholder like `{done}`, typed in `@key`; plurals use the plural syntax:

```json
"today": "Today",
"doneOfTotal": "{done} of {total} done",
"@doneOfTotal": {
  "placeholders": {
    "done": { "type": "int" },
    "total": { "type": "int" }
  }
},
"checkIn": "Check in",
"streak": "{count, plural, =0{Start today} =1{1 day streak} other{{count} day streak}}",
```

`lib/l10n/app_zh.arb` has the same keys in Chinese. Chinese has no plural forms, so `other` alone is enough:

```json
"today": "今天",
"doneOfTotal": "已完成 {done}/{total}",
"checkIn": "打卡",
"streak": "{count, plural, =0{今天开始吧} other{连续 {count} 天}}",
```

See [app_en.arb](final/lib/l10n/app_en.arb) and [app_zh.arb](final/lib/l10n/app_zh.arb) for all messages. After saving, Flutter generates `lib/l10n/app_localizations.dart`.

## 3 Using them in code

`AppLocalizations.of(context)` gives the messages for the current language. Messages with parameters become methods:

```dart
final l10n = AppLocalizations.of(context);
```

```dart
Text(l10n.today, style: Theme.of(context).textTheme.headlineSmall),
const SizedBox(height: 4),
Text(l10n.doneOfTotal(done, total)),
```

```dart
subtitle: Text(l10n.streak(streak)),
```

Dates should follow the language too, so the fixed pattern becomes a locale-aware one:

```dart
final locale = Localizations.localeOf(context).languageCode;
```

```dart
DateFormat.MMMMEEEEd(locale).format(DateTime.now()),
```

The quote data already has a `zh` field, shown in Chinese:

```dart
isChinese ? quote.zh ?? quote.text : quote.text,
```

The text on the other pages is replaced the same way (code in [final](final/lib)).

## 4 Switching languages

In the phone's Settings → HabitDaily → Language, switch between Chinese and English; the UI, dates and quote follow.

<!-- img: chinese-ui.png — the home page in Chinese -->

## Common mistake: iOS needs the languages declared

iOS needs `CFBundleLocalizations` in `ios/Runner/Info.plist`; without it, the app's language option doesn't appear in Settings:

```xml
<key>CFBundleLocalizations</key>
<array>
	<string>en</string>
	<string>zh-Hans</string>
</array>
```

A change to Info.plist needs a new Build & Run. Also, content data (like the quote) can only be multilingual if the data source provides it; UI messages don't cover it.

## Summary

- One ARB file per language; Flutter generates `AppLocalizations`
- Messages with parameters become methods; `plural` handles singular and plural
- iOS needs the supported languages declared in Info.plist

## Key terms

| 中文 | English |
|---|---|
| 国际化 | localization |
| ARB 文件 | ARB file |
| 占位符 | placeholder |
| 复数 | plural |
| 语言区域 | locale |

## Ask AI

> Add English and Chinese to this Flutter app: use flutter_localizations and ARB files, replace all UI text with AppLocalizations, and format dates by language.

## Exercises

1. Make the reminder notification's title and body bilingual too.
