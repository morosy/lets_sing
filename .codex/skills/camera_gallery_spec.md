# .codex/skills/camera_gallery_spec.md

## Goal
採点結果画像を，カメラまたは端末内画像から1枚取得する．

## Camera requirements
- back camera をデフォルトとする
- front / back の切り替えを用意する
- フラッシュ切替を用意する
- プレビューを表示する
- 1枚のみ撮影
- 撮影後の確認ステップを入れる
- `撮り直す` と `この画像を使う` を用意する

## Gallery requirements
- 画像1枚のみ選択
- 画像以外は対象外
- 選択後は確認画面へ進む

## Date policy
- camera: current DateTime
- gallery: EXIF datetime original > fallback current DateTime

## UX rules
- 撮影導線は迷わせない
- 失敗しても戻り先を明確にする
- 権限拒否時は説明を表示する
- 撮影 / 選択キャンセル時にクラッシュさせない

## State design
CameraCaptureState:
- initial
- loading
- ready
- capturing
- preview
- failed

GalleryPickState:
- idle
- picking
- selected
- failed
- cancelled
