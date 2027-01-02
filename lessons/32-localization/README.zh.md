# 32 中英双语界面

English: [README.md](README.md)

<!-- video -->
**视频**：[Bilibili](https://www.bilibili.com/video/BV1oZmgzFESE) · [YouTube](https://youtu.be/Nd07uTbUkLs)
<!-- /video -->

**代码**：起点 [start](start) ｜ 完成 [final](final)

## 本课目标

- 会用 flutter_localizations 和 ARB 文件给 App 做国际化
- 会写带参数和单复数的文案
- 知道 iOS 要在 Info.plist 里声明支持的语言

## 1 配置

国际化（localization）的思路：每种语言一个 ARB 文件，存“键 → 文案”；Flutter 根据 ARB 自动生成一个 `AppLocalizations` 类；代码里只写键，运行时按手机语言取文案。

在 `pubspec.yaml` 里加上 SDK 自带的 flutter_localizations，并打开代码生成：

```yaml
  flutter_localizations:
    sdk: flutter
```

```yaml
flutter:
  generate: true
```

工程根目录新建 `l10n.yaml`，告诉 Flutter ARB 文件放在哪、以哪个为模板：

```yaml
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
nullable-getter: false
```

`MaterialApp` 里注册代理和支持的语言：

```dart
localizationsDelegates: const [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
],
supportedLocales: AppLocalizations.supportedLocales,
```

## 2 写文案

`lib/l10n/app_en.arb` 是英文模板。普通文案就是“键: 文字”；带参数的用占位符（placeholder）`{done}`，并在 `@键` 里说明类型；单复数用复数（plural）语法：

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

`lib/l10n/app_zh.arb` 写同样的键，换成中文。中文没有单复数，`other` 一种就够了：

```json
"today": "今天",
"doneOfTotal": "已完成 {done}/{total}",
"checkIn": "打卡",
"streak": "{count, plural, =0{今天开始吧} other{连续 {count} 天}}",
```

完整的文案见 [app_en.arb](final/lib/l10n/app_en.arb) 和 [app_zh.arb](final/lib/l10n/app_zh.arb)。保存后，Flutter 会生成 `lib/l10n/app_localizations.dart`。

## 3 在代码里用

用 `AppLocalizations.of(context)` 拿到当前语言的文案。带参数的文案变成了方法：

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

日期也要跟着语言格式化，把写死的格式换成按语言区域（locale）的格式：

```dart
final locale = Localizations.localeOf(context).languageCode;
```

```dart
DateFormat.MMMMEEEEd(locale).format(DateTime.now()),
```

每日一句的数据里本来就有 `zh` 字段，中文环境下显示译文：

```dart
isChinese ? quote.zh ?? quote.text : quote.text,
```

其余页面的文字按同样的方法换掉（代码见 [final](final/lib)）。

## 4 切换语言

在手机的“设置 → HabitDaily → 语言”里切换中文和英文，App 的界面、日期、每日一句都跟着变。

<!-- img: chinese-ui.png — 中文界面的首页 -->

## 易错点：iOS 要声明支持的语言

iOS 要在 `ios/Runner/Info.plist` 里声明 `CFBundleLocalizations`，否则系统设置里看不到 App 的语言选项：

```xml
<key>CFBundleLocalizations</key>
<array>
	<string>en</string>
	<string>zh-Hans</string>
</array>
```

改了 Info.plist 要重新 Build & Run。另外，内容数据（比如每日一句）要多语言，得由数据源提供，界面文案管不到它。

## 小结

- 每种语言一个 ARB 文件，Flutter 生成 `AppLocalizations`
- 带参数的文案变成方法，`plural` 处理单复数
- iOS 要在 Info.plist 声明支持的语言

## 本课术语

| 中文 | English |
|---|---|
| 国际化 | localization |
| ARB 文件 | ARB file |
| 占位符 | placeholder |
| 复数 | plural |
| 语言区域 | locale |

## 让 AI 来做

> 给这个 Flutter App 加中英双语：用 flutter_localizations 和 ARB 文件，把所有界面文字换成 AppLocalizations，日期跟着语言格式化。

## 课后练习

1. 把提醒通知的标题和内容也做成中英双语。
