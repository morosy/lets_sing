# Data Model And Persistence Skill

## 目的
`歌いたい` と `歌った` のデータ構造、および永続化方針を統一する。

## モデル

### WishSong
```dart
class WishSong {
    final String id;
    final String title;
    final String? artist;
    final int priority;
    final DateTime createdAt;
    final DateTime updatedAt;
}
```

### SungEntry
```dart
class SungEntry {
    final String id;
    final String title;
    final String? artist;
    final double score;
    final DateTime sungAt;
    final SungSourceType sourceType;
    final String? imagePath;
    final DateTime createdAt;
    final DateTime updatedAt;
}
```

### 集計モデル
```dart
class SungSongSummary {
    final String normalizedKey;
    final String title;
    final String? artist;
    final int singCount;
    final double bestScore;
    final DateTime? lastSungAt;
}
```

## 正規化キー
同じ曲を集約するため、将来的に正規化キー導入を検討する。
MVP では以下程度で可。
- trim
- lowercase
- 連続空白の縮約

## 永続化方針
初期は repository 抽象を切っておく。
後で drift に差し替える。

## drift を採用する場合の方向性
テーブル候補:
- `wish_songs`
- `sung_entries`

### wish_songs
- id
- title
- artist
- priority
- created_at
- updated_at

### sung_entries
- id
- title
- artist
- score
- sung_at
- source_type
- image_path
- created_at
- updated_at

## バリデーション
- `priority`: 1〜10
- `score`: double parse 可能
- `title`: 空文字不可

## Repository の責務
- CRUD
- 一覧取得
- 条件検索
- ソート
- 集計
- 曲単位順位取得

## 実装メモ
MVP の最初から DB を入れなくてもよい。
ただし UI から直接 List を持つ実装にはしない。
必ず Repository 経由で取得する形に寄せる。
