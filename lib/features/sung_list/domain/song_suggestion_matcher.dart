import '../../../core/utils/song_text_normalizer.dart';
import '../../../domain/enums/song_suggestion_reason.dart';
import '../../../domain/models/song_model.dart';
import '../../../domain/models/song_suggestion_model.dart';

class SongSuggestionMatcher {
  const SongSuggestionMatcher._();

  static List<SongSuggestionModel> match({
    required Iterable<SongModel> songs,
    required String title,
    String? artist,
  }) {
    final String trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      return const <SongSuggestionModel>[];
    }

    final String inputExactTitle = trimmedTitle;
    final String inputNormalizedTitle =
        SongTextNormalizer.normalizeForComparison(trimmedTitle);
    final String inputNormalizedArtist =
        SongTextNormalizer.normalizeForComparison(artist ?? '');

    final Map<String, SongSuggestionModel> suggestions =
        <String, SongSuggestionModel>{};

    for (final SongModel song in songs) {
      final SongSuggestionReason? reason = _resolveReason(
        song: song,
        inputExactTitle: inputExactTitle,
        inputNormalizedTitle: inputNormalizedTitle,
        inputNormalizedArtist: inputNormalizedArtist,
      );
      if (reason == null) {
        continue;
      }

      final SongSuggestionModel candidate = SongSuggestionModel(
        songId: song.id,
        title: song.title,
        artist: song.artist,
        matchReason: reason,
      );
      final SongSuggestionModel? current = suggestions[song.id];
      if (current == null ||
          _reasonRank(reason) < _reasonRank(current.matchReason)) {
        suggestions[song.id] = candidate;
      }
    }

    final List<SongSuggestionModel> ordered = suggestions.values.toList();
    ordered.sort((SongSuggestionModel left, SongSuggestionModel right) {
      final int rankCompare = _reasonRank(
        left.matchReason,
      ).compareTo(_reasonRank(right.matchReason));
      if (rankCompare != 0) {
        return rankCompare;
      }
      return left.title.compareTo(right.title);
    });
    return ordered;
  }

  static SongSuggestionReason? _resolveReason({
    required SongModel song,
    required String inputExactTitle,
    required String inputNormalizedTitle,
    required String inputNormalizedArtist,
  }) {
    final String songExactTitle = song.title.trim();
    final String songNormalizedTitle = song.normalizedTitle;
    final String songNormalizedArtist = song.normalizedArtist ?? '';

    if (songExactTitle == inputExactTitle) {
      if (inputNormalizedArtist.isNotEmpty &&
          songNormalizedArtist.isNotEmpty &&
          inputNormalizedArtist != songNormalizedArtist) {
        return SongSuggestionReason.titleMatchArtistDifferent;
      }
      if (inputNormalizedArtist.isEmpty || songNormalizedArtist.isEmpty) {
        return SongSuggestionReason.titleMatchArtistDifferent;
      }
      return SongSuggestionReason.exactTitle;
    }

    if (songNormalizedTitle == inputNormalizedTitle) {
      return SongSuggestionReason.normalizedTitle;
    }

    final int titleDistance = SongTextNormalizer.editDistance(
      songNormalizedTitle,
      inputNormalizedTitle,
    );
    if (songNormalizedArtist.isNotEmpty &&
        inputNormalizedArtist.isNotEmpty &&
        songNormalizedArtist == inputNormalizedArtist &&
        titleDistance > 0 &&
        titleDistance <= 2) {
      return SongSuggestionReason.artistMatchTitleNear;
    }

    if (titleDistance > 0 && titleDistance <= 2) {
      return SongSuggestionReason.titleNearMatch;
    }

    return null;
  }

  static int _reasonRank(SongSuggestionReason reason) {
    return switch (reason) {
      SongSuggestionReason.exactTitle => 0,
      SongSuggestionReason.titleMatchArtistDifferent => 1,
      SongSuggestionReason.normalizedTitle => 2,
      SongSuggestionReason.artistMatchTitleNear => 3,
      SongSuggestionReason.titleNearMatch => 4,
    };
  }
}
