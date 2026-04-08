# UI Implementation Skill

## 参照元
このプロジェクトの UI 実装は `.ui/` 配下の画像を基準とする。

## 対象画像
- `utaitai.png`
- `utaitai_overlay.png`
- `utatta1.png`
- `utatta2.png`
- `utatta3.png`
- `utatta_add_overlay.png`
- `utatta_overlay.png`

## 実装の原則
- Figma の見た目を尊重する
- ただし Flutter の標準コンポーネントに寄せられる部分は無理に完全再現しなくてよい
- 情報階層と導線を壊さない
- 余白、角丸、ボタンサイズ感を優先して合わせる

## 推奨テーマトークン
以下は初期値の目安。必要に応じて UI を見ながら微調整する。

```dart
class AppRadius {
    static const double xs = 8;
    static const double sm = 12;
    static const double md = 16;
    static const double lg = 20;
    static const double xl = 24;
    static const double pill = 999;
}
```

```dart
class AppSpacing {
    static const double xs = 4;
    static const double sm = 8;
    static const double md = 12;
    static const double lg = 16;
    static const double xl = 24;
    static const double xxl = 32;
}
```

## 推奨コンポーネント
- `AppScaffold`
- `PrimaryActionButton`
- `SecondaryActionButton`
- `AppSearchField`
- `AppSortButton`
- `AppListCard`
- `AppBottomNavBar`
- `AppDialogShell`
- `AppDragHandle`

## 歌いたいリスト画面
- FAB はスクロールに追従させない
- 一覧は `ListView` or `CustomScrollView`
- 検索バーとソートボタンは横並び
- 一覧のヘッダ行は固定表示でもよいが、MVP では通常配置で可
- 先頭へ戻るボタンは FAB と干渉しない位置へ

## 歌った画面
- 初期状態は上部余白を広めに取る
- `採点結果を読み込む` は最も強い CTA
- `手動で追加` はセカンダリ CTA
- `歌ったリストを表示` 押下後は DraggableScrollableSheet を優先検討

## オーバーレイ
- `showDialog` または `showGeneralDialog` を用いる
- 背景をやや暗くして前面性を出す
- ダイアログ内フォームは縦並び
- 閉じるボタンは左上寄せ

## アニメーション
- 気付きを促すため、速すぎない
- 目安 220ms〜360ms
- 複合アニメーションは以下を組み合わせる
    - `AnimatedSlide`
    - `AnimatedOpacity`
    - `AnimatedPositioned`
    - `DraggableScrollableSheet`

## ボタン実装ルール
- タップ領域は最低 44dp 以上を意識
- アイコンのみボタンは tooltip を付けることを推奨
- disabled 状態は色だけでなく押せないことが分かるようにする

## UI 実装で避けること
- 1 画面にカラー値を直書きする
- `Padding` の数値を毎回バラバラにする
- カード角丸やボタン角丸を統一せず乱立させる
