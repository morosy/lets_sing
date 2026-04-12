# .codex/skills/song_suggestion_spec.md

## Goal
既存登録曲を活用し，OCR 結果や手入力結果に対して入力候補を提示する．

## Primary identity rule
同一曲判定の主基準は曲名の完全一致とする．

## Suggestion scenarios
候補を出す条件：
1. 曲名が完全一致し，アーティスト名だけ異なる
2. 曲名が完全一致し，アーティスト名が未入力
3. 曲名が1〜数文字だけ異なる
4. 全角半角差だけ異なる
5. スペース有無だけ異なる
6. 記号差だけ異なる
7. アーティスト名が一致し，曲名が近似している

## Suggestion behavior
- 候補は chips / list tiles などで表示する
- タップで title / artist を補完する
- ユーザーが採用しなければ別曲扱いで継続可能
- 候補表示は強制ではなく補助とする

## Normalization rules
比較用の正規化関数を用意する：
- trim
- collapse spaces
- remove full-width / half-width gap when possible
- normalize alnum width
- lowercase for latin chars
- optionally normalize common punctuation

## Matching levels
### Level 1
exact title match

### Level 2
normalized title exact match

### Level 3
small edit distance title match

### Level 4
artist-assisted probable match

## Save behavior
- exact title accepted:
    existing song を再利用可
- exact title but suggestion rejected:
    新規 song として保存可
- ただし内部的には user choice を優先する

## Important
自動マージは禁止．
候補提示までは行うが，最終決定は必ずユーザーに委ねること．
