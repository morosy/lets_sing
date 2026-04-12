# .codex/skills/image_import_flow.md

## Purpose
`歌ったリスト` における画像読み込みフローを実装するためのスキル定義．
このファイルは Codex が実装方針を誤らないためのガイドである．

## Scope
対象は以下：
- `採点結果を読み込む` タップ後の分岐
- カメラ撮影
- フォルダからの画像選択
- 日付取得
- OCR 解析パイプラインへの接続
- 確認画面への遷移
- 失敗時の手動入力導線

## Required user flow
1. User taps `採点結果を読み込む`
2. Show two choices:
    - `採点結果を撮影する`
    - `フォルダから選択する`
3. Get one image
4. Resolve image date
5. Run OCR extractor
6. Open review screen
7. User edits fields if needed
8. Save to DB

## UI requirements
- 分岐 UI は軽量な BottomSheet か Dialog を推奨
- カメラ画面はフルスクリーン
- 撮影後は「使用する / 撮り直す」が必要
- ギャラリー選択後は直ちに確認画面へ遷移してよい

## Architecture requirements
- UI はサービスを直接呼ばない
- Presentation -> UseCase -> Repository -> DataSource の流れを守る
- OCR は interface に依存する
- Camera / Gallery / EXIF / OCR を分離する

## Data contract
ImageImportSource:
- camera
- gallery

ImportedScoreDraft:
- imagePath
- source
- capturedAt
- title
- artist
- score
- rawText
- hasRequiredFields
- errorType

## Error handling
- Image pick cancelled:
    - just return previous screen
- Camera init failed:
    - show retry + cancel
- OCR failed:
    - open manual recovery flow
- Required fields missing:
    - show message and move to manual input

## Notes
- 初期段階では OCR は stub 実装でもよい
- 先にフローを成立させること
- 必須情報不足時の導線を必ず実装すること
