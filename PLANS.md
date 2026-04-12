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
- 採点結果画面を撮影または画像選択し、できるだけ自動入力したい
- OCR が失敗しても最小限の修正で登録したい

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
- 採点結果画像の読み込み
    - 撮影
    - フォルダから選択
- OCR 解析
- OCR 結果確認画面
- 手動追加
- 手動フォールバック
- 歌ったリストの表示 / 非表示
- ボトムシート風アニメーション
- 曲詳細表示
- 過去スコア一覧と順位表示
- 同一曲候補のサジェスト表示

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

### 5.4 採点結果読み込み方法選択
`採点結果を読み込む` タップ時に、以下の 2 択を提示する。
- `採点結果を撮影する`
- `フォルダから選択する`

実装形式は以下のいずれかとする。
- BottomSheet
- Dialog
- ActionSheet 風 UI

要件:
- 2 択が明快であること
- キャンセルしやすいこと
- 既存 UI のトーンを崩さないこと

### 5.5 採点結果を撮影する
#### 要件
- カメラを起動する
- 写真を 1 枚撮影できる
- 主要機能として以下を提供する
    - フラッシュ切替
    - イン / アウトカメラ切替
- 撮影後の確認ステップを持つ
    - `この画像を使う`
    - `撮り直す`
- 撮影確定後に OCR 解析へ進む

#### 日付
- 撮影時点の日時を採用する

### 5.6 フォルダから選択する
#### 要件
- フォルダ内から写真を 1 枚選択する
- 選択後、撮影部分はスキップして OCR 解析へ進む
- 写真以外は極力選択対象から外す

#### 日付
- EXIF 情報を優先して撮影日時を取得する
- EXIF が取得できない場合は現在日時を採用する

### 5.7 OCR 結果確認画面
OCR または仮解析で取得した結果を確認・修正する画面を用意する。

#### 表示 / 編集項目
- 曲名
- アーティスト名
- 得点
- 日付

#### ルール
- 曲名: 必須
- 得点: 必須
- アーティスト名: 任意
- 日付は自動取得値を初期値とする
- ユーザーが誤認識箇所を修正できるようにする
- OCR の生結果を直接保存してはならない

### 5.8 OCR 必須情報不足時のフォールバック
曲名または得点が取得できなかった場合、以下の動作を行う。
1. エラーメッセージを表示する
2. 手動入力へ遷移できるようにする
3. 可能なら画像パスと日付を引き継ぐ

想定メッセージ:
- `採点結果から必要な情報を取得できませんでした。手動で入力してください。`

### 5.9 歌った画面（一覧表示）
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

### 5.10 歌った手動追加オーバーレイ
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

### 5.11 歌った詳細オーバーレイ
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

### 6.2 Song
歌唱履歴用の曲マスタ。

```text
id: String
title: String
artist: String?
normalizedTitle: String
normalizedArtist: String?
createdAt: DateTime
updatedAt: DateTime
```

### 6.3 SungEntry
1 回の歌唱結果を表す。

```text
id: String
songId: String
score: double
sungAt: DateTime
sourceType: SungSourceType
imagePath: String?
rawOcrText: String?
createdAt: DateTime
updatedAt: DateTime
```

### 6.4 ImportedScoreDraft
画像読み込みから確認画面までの一時データ。

```text
imagePath: String
sourceType: SungSourceType
capturedAt: DateTime
title: String?
artist: String?
score: double?
rawOcrText: String?
hasRequiredFields: bool
```

### 6.5 SungSongSummary
一覧表示用の集計モデル。

```text
songId: String
normalizedKey: String
title: String
artist: String?
singCount: int
bestScore: double
lastSungAt: DateTime?
```

### 6.6 SongScoreRankItem
詳細表示用の順位付きデータ。

```text
rank: int
sungAt: DateTime
score: double
```

### 6.7 SongSuggestion
既存曲候補を表す。

```text
songId: String
title: String
artist: String?
matchReason: SongSuggestionReason
```

### 6.8 Enum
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

enum SongSuggestionReason {
    exactTitle,
    normalizedTitle,
    titleNearMatch,
    titleMatchArtistDifferent,
    artistMatchTitleNear,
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

### 7.3 サジェスト検索
既存曲との候補照合用。
比較時は以下の正規化を検討する。
- trim
- 英数字の全角半角吸収
- 英字小文字化
- スペース差吸収
- 一部記号差吸収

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

## 9. 同一曲判定仕様
- 主基準は **曲名の完全一致**
- 曲名が完全一致し、アーティスト名が異なる場合はサジェスト候補として表示する
- 曲名が完全一致し、アーティスト名が未入力の場合もサジェスト候補として表示する
- 曲名が近い場合は候補表示のみに使う
- 候補をユーザーが採用した場合は既存曲として扱う
- 候補を採用しなかった場合は別曲として保存できる
- 自動マージは行わない

## 10. 状態管理方針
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
- `imageImportOptionProvider`
- `cameraCaptureProvider`
- `galleryPickProvider`
- `importReviewProvider`
- `songSuggestionProvider`

## 11. 永続化方針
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
- Song / SungEntry 分離
- 正規化文字列の保持

## 12. アニメーション仕様

### 12.1 歌ったリスト一覧のせり上がり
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

### 12.2 先頭へ戻るボタン
- 条件: リスト先頭が隠れたとき
- 表示: フェード + スライド程度でよい
- 位置: FAB と干渉しない位置

### 12.3 画像読み込み導線
- 分岐 UI は自然に出現すること
- カメラ撮影後の確認ステップは、戻る / 撮り直す導線が分かりやすいこと
- OCR 結果確認画面への遷移は唐突にならないこと

## 13. 入力バリデーション

### 13.1 歌いたい追加
- 曲名必須
- 優先度必須
- アーティスト名は任意

### 13.2 歌った手動追加
- 曲名必須
- 得点必須
- 得点は数値と小数点のみ
- 0〜100 の範囲制限は後から導入してよいが、MVP 時点では推奨

### 13.3 OCR 確認画面
- 曲名必須
- 得点必須
- 得点は `double` に parse 可能であること
- アーティスト名は任意
- 日付は取得済み値を利用する

## 14. OCR に関する段階方針
OCR は段階実装とする。

### Phase A
- 画像取得
- 日付取得
- OCR service interface 定義
- 仮の解析結果または stub 実装
- 確認画面と保存導線

### Phase B
- OCR 本実装
- 曲名 / アーティスト名 / 得点の抽出精度向上
- 前処理 / トリミング / 解析改善

## 15. エラーハンドリング方針
- カメラ権限拒否時:
    - 説明表示
    - 再試行またはキャンセル
- 画像選択キャンセル時:
    - 現画面へ戻る
- OCR 失敗時:
    - 手動入力導線を出す
- 曲名または得点未取得時:
    - エラーメッセージ + 手動入力への遷移
- アプリをクラッシュさせず、必ず次の行動を示す

## 16. 画面遷移方針
- 下部ナビゲーションでタブ切替
- 追加 UI は基本的に dialog / modal sheet
- 詳細は overlay dialog で実装
- 画像読み込みは以下の流れを想定
    1. `歌った` タブ
    2. `採点結果を読み込む`
    3. `撮影` または `フォルダ選択`
    4. OCR 確認画面
    5. 保存
    6. 一覧 / 詳細へ反映

## 17. ディレクトリ設計案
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
        utils/
    domain/
        enums/
        models/
        repositories/
    data/
        local/
            dto/
            datasource/
        datasources/
        repositories/
        normalizers/
        matchers/
    application/
        providers/
        services/
        usecases/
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
            camera/
            review/
        settings/
            pages/
```

## 18. 使用パッケージ候補

### 必須候補
- `flutter_riverpod`
- `go_router` または標準ナビゲーション
- `intl`

### 画像読み込み候補
- `camera`
- `image_picker`
- `file_picker`
- `path_provider`
- `permission_handler`
- `native_exif`

### OCR 候補
- `google_mlkit_text_recognition`

### 将来候補
- `drift`
- `drift_flutter`

## 19. MVP 完了条件
以下が成立したら MVP とみなす。
- 3 タブ移動できる
- 歌いたい曲を追加できる
- 歌いたい曲を検索 / ソートできる
- 歌った結果を手動追加できる
- 歌った一覧を下から表示できる
- 詳細オーバーレイを開ける
- 画像取り込みの入口がある
- 画像取得後に確認画面へ進める
- 必須情報不足時に手動入力へ逃がせる
- ダミーデータでなくローカル保存される、または保存切替直前まで抽象化済み

## 20. 未決事項
- 設定画面の詳細
- バックアップ方式
- OCR UI 詳細
- OCR 抽出ロジックの精度設計
- 曲名正規化の深さ
- 日本語ソートの厳密対応
- サジェスト UI の最終形

## 21. 実装順序提案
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
11. 画像取り込み分岐 UI
12. カメラ / フォルダ選択導線
13. OCR 確認画面
14. 手動フォールバック
15. サジェスト基礎実装
16. OCR service interface
17. OCR 仮実装
18. 設定画面 placeholder
