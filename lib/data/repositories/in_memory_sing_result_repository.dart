import '../../core/utils/song_text_normalizer.dart';
import '../../domain/enums/sung_source_type.dart';
import '../../domain/models/sing_result_entry_model.dart';
import '../../domain/models/sing_result_model.dart';
import '../../domain/models/song_model.dart';
import '../../domain/models/song_suggestion_model.dart';
import '../../domain/repositories/sing_result_repository.dart';
import '../../features/sung_list/domain/song_suggestion_matcher.dart';

class InMemorySingResultRepository implements SingResultRepository {
  InMemorySingResultRepository() {
    _entries = <SingResultEntryModel>[
      _createSeed(
        title: '残酷な天使のテーゼ',
        artist: '高橋洋子',
        score: 98.543,
        createdAt: DateTime(2025, 12, 31),
      ),
      _createSeed(
        title: '残酷な天使のテーゼ',
        artist: '高橋洋子',
        score: 93.001,
        createdAt: DateTime(2025, 3, 1),
      ),
      _createSeed(
        title: 'シルエット',
        artist: 'KANA-BOON',
        score: 87.320,
        createdAt: DateTime(2024, 11, 8),
      ),
      _createSeed(
        title: 'マリーゴールド',
        artist: 'あいみょん',
        score: 91.220,
        createdAt: DateTime(2024, 8, 17),
      ),
      _createSeed(
        title: 'マリーゴールド',
        artist: 'あいみょん',
        score: 95.184,
        createdAt: DateTime(2025, 1, 26),
      ),
    ];
  }

  late List<SingResultEntryModel> _entries;

  @override
  List<SingResultEntryModel> fetchAll() {
    return List<SingResultEntryModel>.from(_entries);
  }

  @override
  List<SongSuggestionModel> suggestSongs({
    required String title,
    String? artist,
  }) {
    return SongSuggestionMatcher.match(
      songs: _uniqueSongs(),
      title: title,
      artist: artist,
    );
  }

  @override
  SingResultEntryModel save({
    required String title,
    String? artist,
    required double score,
    required DateTime sungAt,
    required SungSourceType sourceType,
    String? imagePath,
    String? rawOcrText,
    String? selectedSongId,
    bool createNewSong = false,
  }) {
    final DateTime now = DateTime.now();
    final String trimmedTitle = title.trim();
    final String? trimmedArtist = _nullableTrim(artist);
    SongModel? targetSong = _findSongById(selectedSongId);

    if (!createNewSong && targetSong == null) {
      targetSong = _findSongByExactTitle(trimmedTitle);
    }

    if (targetSong != null &&
        (targetSong.artist == null || targetSong.artist!.isEmpty) &&
        trimmedArtist != null) {
      targetSong = targetSong.copyWith(
        artist: trimmedArtist,
        normalizedArtist: SongTextNormalizer.normalizeForComparison(
          trimmedArtist,
        ),
        updatedAt: now,
      );
      _replaceSong(targetSong);
    }

    final SongModel song =
        targetSong ??
        SongModel(
          id: 'song_${now.microsecondsSinceEpoch}',
          title: trimmedTitle,
          artist: trimmedArtist,
          normalizedTitle: SongTextNormalizer.normalizeForComparison(
            trimmedTitle,
          ),
          normalizedArtist: trimmedArtist == null
              ? null
              : SongTextNormalizer.normalizeForComparison(trimmedArtist),
          createdAt: now,
          updatedAt: now,
        );

    final SingResultEntryModel entry = SingResultEntryModel(
      song: song,
      singResult: SingResultModel(
        id: 'result_${now.microsecondsSinceEpoch}',
        songId: song.id,
        score: score,
        sungAt: sungAt,
        sourceType: sourceType,
        imagePath: imagePath,
        rawOcrText: rawOcrText,
        createdAt: now,
        updatedAt: now,
      ),
    );

    _entries = <SingResultEntryModel>[entry, ..._entries];
    return entry;
  }

  SingResultEntryModel _createSeed({
    required String title,
    required String artist,
    required double score,
    required DateTime createdAt,
  }) {
    final String songId = 'song_${title.hashCode}_${artist.hashCode}'
        .replaceAll('-', '_');
    final String? trimmedArtist = _nullableTrim(artist);
    return SingResultEntryModel(
      song: SongModel(
        id: songId,
        title: title,
        artist: trimmedArtist,
        normalizedTitle: SongTextNormalizer.normalizeForComparison(title),
        normalizedArtist: trimmedArtist == null
            ? null
            : SongTextNormalizer.normalizeForComparison(trimmedArtist),
        createdAt: createdAt,
        updatedAt: createdAt,
      ),
      singResult: SingResultModel(
        id: 'result_${createdAt.millisecondsSinceEpoch}_$score',
        songId: songId,
        score: score,
        sungAt: createdAt,
        sourceType: SungSourceType.manual,
        createdAt: createdAt,
        updatedAt: createdAt,
      ),
    );
  }

  Iterable<SongModel> _uniqueSongs() {
    final Map<String, SongModel> songs = <String, SongModel>{};
    for (final SingResultEntryModel entry in _entries) {
      songs.putIfAbsent(entry.song.id, () => entry.song);
    }
    return songs.values;
  }

  SongModel? _findSongById(String? songId) {
    if (songId == null || songId.isEmpty) {
      return null;
    }
    for (final SongModel song in _uniqueSongs()) {
      if (song.id == songId) {
        return song;
      }
    }
    return null;
  }

  SongModel? _findSongByExactTitle(String title) {
    final String normalizedTitle = SongTextNormalizer.normalizeForDisplaySearch(
      title,
    );
    for (final SongModel song in _uniqueSongs()) {
      if (SongTextNormalizer.normalizeForDisplaySearch(song.title) ==
          normalizedTitle) {
        return song;
      }
    }
    return null;
  }

  void _replaceSong(SongModel updatedSong) {
    _entries = _entries.map((SingResultEntryModel entry) {
      if (entry.song.id != updatedSong.id) {
        return entry;
      }
      return entry.copyWith(song: updatedSong);
    }).toList();
  }

  String? _nullableTrim(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}
