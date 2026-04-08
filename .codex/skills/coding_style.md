# Coding Style Skill

## 文字コードと改行
- UTF-8
- LF

## インデント
- スペース 4 つ

## 波括弧
- 1 行でも必ず付ける

```dart
if (value.isEmpty) {
    return;
}
```

## 命名
- class: `UpperCamelCase`
- variable / function: `lowerCamelCase`
- file: `snake_case.dart`

## Widget の書き方
- 可能なら const を付ける
- build 内で複雑な処理をしない
- 長い widget tree は private widget / 別 file に切る

## コメント方針
- 「何をしているか」ではなく「なぜそうするか」を書く
- obvious なコメントは避ける

## 例
悪い例:
```dart
// count を 1 増やす
count++;
```

良い例:
```dart
// 初回表示時に FAB と重ならないよう、一定スクロール量でのみ表示する
```

## null 安全
- 不要な `!` は使わない
- 型で表現できるものは型で表現する

## Formatter / Lint
- `dart format .`
- `flutter analyze`
を通すことを基本とする
