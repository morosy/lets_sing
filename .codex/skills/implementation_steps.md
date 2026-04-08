# Implementation Steps Skill

## Codex が最初に着手する順番
1. テーマと共通 UI 部品を作る
2. 下部ナビゲーションを作る
3. 歌いたいリスト画面を作る
4. 歌いたい追加ダイアログを作る
5. 歌った画面の初期状態を作る
6. 歌った手動追加ダイアログを作る
7. 歌った一覧シートを作る
8. 歌った詳細ダイアログを作る
9. 状態管理を整理する
10. 永続化を導入する

## 最初のスコープ
OCR は後回し。
まずは UI とローカルデータ操作がつながることを最優先にする。

## 初回作業で用意したいもの
- `AppTheme`
- `AppColors`
- `AppSpacing`
- `AppBottomNavBar`
- `PrimaryButton`
- `SecondaryButton`
- `SearchField`
- `SortMenuButton`

## 仮データ方針
初期は UI 再現のため仮データで良い。
ただし、あとで Repository に差し替えやすいよう分離する。
