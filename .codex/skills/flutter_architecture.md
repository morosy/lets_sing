# Flutter Architecture Skill

## 目的
このプロジェクトで Flutter 実装を進める際の基本アーキテクチャを統一する。

## 基本方針
- MVP を素早く作る
- ただし画面にロジックを埋め込みすぎない
- 将来の OCR / DB / バックアップ機能追加に耐える構造にする

## 推奨構成
```text
lib/
    app/
    shared/
    domain/
    data/
    application/
    presentation/
```

## 各層の責務

### presentation
- 画面
- ダイアログ
- ボトムシート
- UI コンポーネント
- 画面固有のイベント受け渡し

### application
- Provider
- UseCase 相当の処理
- UI から見た状態整形
- Repository 呼び出し

### domain
- Entity / Model
- Enum
- Repository interface
- ビジネスルール

### data
- Repository 実装
- Local datasource
- DTO / mapper

### shared
- テーマ
- 色
- スペーシング
- 共通 widget
- formatter / validator / helper

## Riverpod 運用ルール
- Provider 名は役割が分かるものにする
- 画面用の一時状態と永続状態を分離する
- フィルタ / ソート / クエリは個別 Provider で持つ
- 集計済み一覧は derived provider で生成する

## 画面肥大化防止
以下のどれかに該当したら分割を検討する。
- build が 150 行を超える
- private widget が 5 個を超える
- フォームバリデーションが複数ある
- アニメーション制御が 2 種類以上ある

## ルーティング
初期は `IndexedStack` + 下部ナビゲーションで十分。
深いルーティングが必要になった時点で `go_router` 導入を検討する。

## Repository 設計
初期インターフェース例:
```dart
abstract class WishSongRepository {
    Future<List<WishSong>> fetchAll();
    Future<void> add(WishSong song);
    Future<void> update(WishSong song);
    Future<void> delete(String id);
}
```

```dart
abstract class SungEntryRepository {
    Future<List<SungEntry>> fetchAll();
    Future<void> add(SungEntry entry);
    Future<List<SongScoreRankItem>> fetchRanksBySong({
        required String title,
        String? artist,
    });
}
```

## 実装判断の優先順位
1. UI の再現性
2. 将来拡張しやすい責務分離
3. テストしやすさ
4. パフォーマンス最適化
