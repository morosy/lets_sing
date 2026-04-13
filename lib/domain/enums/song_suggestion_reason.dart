enum SongSuggestionReason {
  exactTitle,
  normalizedTitle,
  titleNearMatch,
  titleMatchArtistDifferent,
  artistMatchTitleNear;

  String get label {
    return switch (this) {
      SongSuggestionReason.exactTitle => '曲名一致',
      SongSuggestionReason.normalizedTitle => '表記ゆれ一致',
      SongSuggestionReason.titleNearMatch => '曲名が近い',
      SongSuggestionReason.titleMatchArtistDifferent => '曲名一致・アーティスト差異',
      SongSuggestionReason.artistMatchTitleNear => 'アーティスト一致・曲名近似',
    };
  }
}
