import '../../domain/models/sing_result_entry_model.dart';
import '../../domain/models/sing_result_model.dart';
import '../../domain/models/song_model.dart';
import '../../domain/repositories/sing_result_repository.dart';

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
  SingResultEntryModel add({
    required String title,
    required String artist,
    required double score,
  }) {
    final String normalizedTitle = title.trim().toLowerCase();
    final String normalizedArtist = artist.trim().toLowerCase();

    SongModel? existingSong;
    for (final SingResultEntryModel entry in _entries) {
      final SongModel song = entry.song;
      final bool isSameSong =
          song.title.trim().toLowerCase() == normalizedTitle &&
          song.artist.trim().toLowerCase() == normalizedArtist;
      if (isSameSong) {
        existingSong = song;
        break;
      }
    }

    final SongModel song =
        existingSong ??
        SongModel(
          id: 'song_${DateTime.now().microsecondsSinceEpoch}',
          title: title.trim(),
          artist: artist.trim(),
        );

    final SingResultEntryModel entry = SingResultEntryModel(
      song: song,
      singResult: SingResultModel(
        id: 'result_${DateTime.now().microsecondsSinceEpoch}',
        songId: song.id,
        score: score,
        createdAt: DateTime.now(),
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
    return SingResultEntryModel(
      song: SongModel(id: songId, title: title, artist: artist),
      singResult: SingResultModel(
        id: 'result_${createdAt.millisecondsSinceEpoch}_$score',
        songId: songId,
        score: score,
        createdAt: createdAt,
      ),
    );
  }
}
