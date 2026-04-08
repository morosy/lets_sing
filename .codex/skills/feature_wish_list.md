# Feature Skill: Wish List

## 対象
`歌いたいリスト` タブの実装ルール。

## 必須機能
- 一覧表示
- 追加ダイアログ
- 検索
- ソート
- 先頭へ戻るボタン

## 追加ダイアログ仕様
入力:
- 曲名: 必須
- アーティスト名: 任意
- 優先度: 必須、1〜10

UI:
- `.ui/utaitai_overlay.png` を参照
- タイトル `歌いたい曲を追加`
- 左上に閉じるボタン
- 最下部に `追加` ボタン

## 検索仕様
- 曲名、アーティスト名の両方を対象
- `contains` ベースでよい
- 空検索なら全件表示

## ソート仕様
- フィールド:
    - 曲名
    - アーティスト名
    - 優先度
- 順序:
    - 昇順
    - 降順

## UI 実装メモ
- FAB は画面右下を基本
- 先頭へ戻るボタンは FAB と重ならないよう左下または FAB の上に配置
- テーブル風ヘッダは単純 Row 実装でよい
- 行タップ時の詳細は現段階では不要
- 編集 / 削除導線は MVP では未実装でも可

## 推奨 Widget 分割
- `WishListPage`
- `WishListToolbar`
- `WishListHeaderRow`
- `WishSongCard`
- `AddWishSongDialog`
- `BackToTopButton`
