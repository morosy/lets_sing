# PLANS.md

## 1. プロジェクト定義
- プロジェクト名: `lets_sing`
- アプリ名: `Let's Sing!!`（暫定）
- 開発方式: Flutter によるクロスプラットフォーム開発
- 対象プラットフォーム: Android / iOS

## 2. アプリの目的
カラオケで歌った履歴と採点結果を蓄積し、曲ごとの成長を振り返られるようにする。
また、歌いたい曲を別リストとして管理し、次回のカラオケ候補を整理できるようにする。

## 3. 想定ユースケース
- カラオケ後に採点結果を保存したい
- 同じ曲の過去最高点や順位を見たい
- 次に歌う候補曲を整理したい
- 歌える曲・歌いたい曲を一覧で探したい

## 4. 機能一覧

### 4.1 歌いたいリスト
- 一覧表示
- 曲追加
- 曲名 / アーティスト名による検索
- ソート
    - 曲名 昇順 / 降順
    - アーティスト名 昇順 / 降順
    - 優先度 昇順 / 降順
- 先頭へ戻るボタン表示
- 将来的な編集 / 削除拡張を考慮

### 4.2 歌った
- 採点結果 OCR 導線
    - 撮影
    - 画像を選択
- 手動追加
- 歌ったリストの表示 / 非表示
- ボトムシート風アニメーション
- 曲詳細表示
- 過去スコア一覧と順位表示

### 4.3 設定
- プレースホルダ
- 将来的に以下を想定
    - バックアップ
    - インポート / エクスポート
    - OCR 設定
    - テーマ / 表示設定

## 5. 画面設計

### 5.1 共通
- 下部ナビゲーションバーを全画面共通で表示
- タブ:
    - `歌いたい`
    - `歌った`
    - `設定`

### 5.2 歌いたいリスト画面
参照: `.ui/utaitai.png`

#### 表示要素
- タイトル `歌いたいリスト`
- 検索バー
- ソートボタン
- 一覧ヘッダ
    - 曲名
    - アーティスト名
    - 優先度
- 一覧カード
- FAB `曲を追加する`
- 先頭へ戻るボタン（条件表示）

#### 追加オーバーレイ
参照: `.ui/utaitai_overlay.png`

入力項目:
- 曲名: 必須
- アーティスト名: 任意
- 優先度: 必須、1〜10

バリデーション:
- 曲名が空ならエラー
- 優先度未設定は不可
- 優先度は整数で保持

### 5.3 歌った画面（初期状態）
参照: `.ui/utatta1.png`

#### 表示要素
- タイトル `歌ったリスト`
- `採点結果を読み込む` 大ボタン
- `手動で追加` ボタン
- `歌ったリストを表示` ボタン

### 5.4 歌った画面（一覧表示）
参照:
- `.ui/utatta2.png`
- `.ui/utatta3.png`

#### 一覧表示仕様
- 下からせり上がる一覧ウィンドウ
- ハンドルバーあり
- 検索バーあり
- ソートボタンあり
- ヘッダ:
    - 曲名
    - 歌った回数
    - 最高点
- 行タップで詳細表示
- 上方向へのドラッグで拡大可能

### 5.5 歌った手動追加オーバーレイ
参照: `.ui/utatta_add_overlay.png`

入力項目:
- 曲名: 必須
- アーティスト名: 任意
- 得点: 必須

バリデーション:
- 曲名必須
- 得点必須
- 得点は数値と `.` のみ許可
- 保存時は `double` として扱う

### 5.6 歌った詳細オーバーレイ
参照: `.ui/utatta_overlay.png`

表示項目:
- 曲名
- アーティスト名
- 順位
- 歌った日
- 点数
- 閉じるボタン

## 6. データモデル案

### 6.1 WishSong
```text
id: String
title: String
artist: String?
priority: int
createdAt: DateTime
updatedAt: DateTime
```

### 6.2 SungEntry
```text
id: String
title: String
artist: String?
score: double
sungAt: DateTime
sourceType: SungSourceType
imagePath: String?
createdAt: DateTime
updatedAt: DateTime
```

### 6.3 SungSongSummary
一覧表示用の集計モデル。

```text
normalizedKey: String
title: String
artist: String?
singCount: int
bestScore: double
lastSungAt: DateTime?
```

### 6.4 SongScoreRankItem
詳細表示用の順位付きデータ。

```text
rank: int
sungAt: DateTime
score: double
```

### 6.5 Enum
```text
enum WishSortField {
    title,
    artist,
    priority,
}

enum SortOrder {
    ascending,
    descending,
}

enum SungSortField {
    title,
    singCount,
    bestScore,
}

enum SungSourceType {
    manual,
    camera,
    gallery,
}
```

## 7. 検索仕様

### 7.1 歌いたいリスト
検索対象:
- 曲名
- アーティスト名

方式:
- 前方一致に限定しない
- 大文字小文字差は吸収
- ひらがな / カタカナ正規化は将来対応候補
- 初期実装では単純 contains で可

### 7.2 歌った一覧
検索対象:
- 曲名
- アーティスト名

## 8. ソート仕様

### 8.1 歌いたいリスト
- 曲名: 五十音順相当の文字列ソート
- アーティスト名: 五十音順相当の文字列ソート
- 優先度: 数値ソート

備考:
- 初期実装では Dart 文字列比較で可
- 厳密な日本語ソートが必要になったら別途改善

### 8.2 歌った一覧
候補:
- 曲名
- 歌った回数
- 最高点

初期 UI の Figma 上は `名前順` が見えるため、MVP は `名前順` を優先実装し、拡張で他項目を追加してよい。

## 9. 状態管理方針
Riverpod を採用する。

### 想定 Provider
- `bottomNavIndexProvider`
- `wishListProvider`
- `wishListQueryProvider`
- `wishSortProvider`
- `showBackToTopButtonProvider`
- `sungEntriesProvider`
- `sungListSheetStateProvider`
- `sungListQueryProvider`
- `sungSortProvider`

## 10. 永続化方針
MVP では以下の段階的導入を許可する。

### Phase 1
- インメモリ
- UI 優先

### Phase 2
- Repository 抽象化
- Local datasource 導入

### Phase 3
- drift による DB 永続化
- 集計クエリ実装

## 11. アニメーション仕様

### 11.1 歌ったリスト一覧のせり上がり
- トリガ: `歌ったリストを表示` ボタン押下
- 挙動:
    1. 上部 2 ボタンが少し上へ移動
    2. 下部から一覧ウィンドウが上昇
    3. ドラッグハンドルが見える状態で停止
- 速度:
    - 速すぎず、ユーザーが「スワイプ可能」と気付ける程度
- 技術候補:
    - `AnimatedPositioned`
    - `AnimatedSlide`
    - `DraggableScrollableSheet`

### 11.2 先頭へ戻るボタン
- 条件: リスト先頭が隠れたとき
- 表示: フェード + スライド程度でよい
- 位置: FAB と干渉しない位置

## 12. 入力バリデーション

### 12.1 歌いたい追加
- 曲名必須
- 優先度必須
- アーティスト名は任意

### 12.2 歌った手動追加
- 曲名必須
- 得点必須
- 得点は数値と小数点のみ
- 0〜100 の範囲制限は後から導入してよいが、MVP 時点では推奨

## 13. OCR に関する暫定方針
現段階では本実装しない。
実装するのは以下まで。
- `採点結果を読み込む` 押下時のアクション導線
- 将来的な分岐先の placeholder
    - 撮影
    - 画像を選択

## 14. 画面遷移方針
- 下部ナビゲーションでタブ切替
- 追加 UI は基本的に dialog / modal sheet
- 詳細は overlay dialog で実装

## 15. ディレクトリ設計案
```text
lib/
    main.dart
    app/
        app.dart
        bootstrap.dart
        router.dart
    shared/
        constants/
        extensions/
        theme/
        widgets/
    domain/
        enums/
        models/
        repositories/
    data/
        local/
            dto/
            datasource/
        repositories/
    application/
        providers/
        services/
    presentation/
        navigation/
        wish_list/
            pages/
            widgets/
            dialogs/
        sung_list/
            pages/
            widgets/
            dialogs/
            sheets/
        settings/
            pages/
```

## 16. 使用パッケージ候補

### 必須候補
- `flutter_riverpod`
- `go_router` または標準ナビゲーション
- `intl`

### 将来候補
- `drift`
- `drift_flutter`
- `path_provider`
- `image_picker`
- `camera`
- `google_mlkit_text_recognition`

## 17. MVP 完了条件
以下が成立したら MVP とみなす。
- 3 タブ移動できる
- 歌いたい曲を追加できる
- 歌いたい曲を検索 / ソートできる
- 歌った結果を手動追加できる
- 歌った一覧を下から表示できる
- 詳細オーバーレイを開ける
- ダミーデータでなくローカル保存される、または保存切替直前まで抽象化済み

## 18. 未決事項
- 設定画面の詳細
- バックアップ方式
- OCR UI 詳細
- OCR 後の補正フロー
- 曲名正規化の深さ
- 重複曲判定ロジック

## 19. 実装順序提案
1. テーマ / 配色 / 共通コンポーネント
2. 下部ナビゲーション
3. 歌いたいリスト画面
4. 歌いたい追加ダイアログ
5. 歌った初期画面
6. 歌った手動追加ダイアログ
7. 歌った一覧シート
8. 歌った詳細ダイアログ
9. Repository 抽象化
10. ローカル保存
11. OCR 導線 placeholder
12. 設定画面 placeholder
