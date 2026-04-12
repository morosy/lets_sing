# .codex/skills/db_extension_for_import.md

## Goal
画像読み込み後の保存処理が，既存の `歌ったリスト` 集計・ソート・詳細表示に耐えられるように DB 設計を整理する．

## Core entities

### Song
- id
- title
- artistNullable
- normalizedTitle
- normalizedArtist
- createdAt
- updatedAt

### SingResult
- id
- songId
- score
- sungAt
- sourceType
- imagePathNullable
- rawOcrTextNullable
- createdAt

## Rules
- Song は曲単位のマスタ
- SingResult は1回の歌唱結果
- `歌った回数` は SingResult の件数集計で表現する
- `最高点` は MAX(score) 集計で表現する

## Why this structure
- OCR / 手入力 / 将来の再解析に対応しやすい
- 1曲に複数回の結果を紐づけられる
- 曲詳細画面でランキングを出しやすい
- 検索・ソートに必要な情報を集計しやすい

## Suggested queries
- song list with count and max score
- results of one song ordered by score desc
- results of one song ordered by date desc
- suggestions by normalizedTitle

## Important
- `歌った回数+1` を別カラムで持つより，まずは集計で表現する
- パフォーマンス問題が出たらキャッシュ列や View を検討する
- 保存処理の時点で normalizedTitle / normalizedArtist を作っておく
