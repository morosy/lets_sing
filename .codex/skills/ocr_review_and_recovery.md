# .codex/skills/ocr_review_and_recovery.md

## Goal
OCR で取得した情報をそのまま保存せず，ユーザー確認を必ず挟む．

## Required fields
- 曲名：必須
- 得点：必須
- アーティスト名：任意
- 日付：自動取得

## Review screen behavior
- OCR 結果を初期値として表示
- 曲名，アーティスト名，得点を編集可能にする
- 日付は初期値表示し，必要なら編集可能にする設計も可
- 保存前に validate を実行する

## Validation
- title.trim().isNotEmpty
- score is parseable double
- score range は現時点では 0.0〜100.0 を想定してもよいが，将来拡張しやすくする
- artist is optional

## Recovery flow
When title or score is missing:
1. show message:
   `採点結果から必要な情報を取得できませんでした．手動で入力してください．`
2. open manual recovery screen
3. keep image path and date if available
4. user fills missing fields
5. save normally

## OCR abstraction
Do not hardcode OCR logic in screen.
Use an interface like:
- ScoreImageTextExtractor

It should return:
- extracted title
- extracted artist
- extracted score
- raw text
- confidence or parse status if available

## Notes
- OCR は誤認識前提
- 保存前の確認は必須
- 手動入力への退避導線を最優先で完成させる
