import '../../core/utils/song_text_normalizer.dart';
import '../../domain/models/song_model.dart';
import '../../domain/models/wish_song_entry_model.dart';
import '../../domain/models/wish_song_model.dart';
import '../../domain/repositories/wish_song_repository.dart';

class InMemoryWishSongRepository implements WishSongRepository {
  InMemoryWishSongRepository()
    : _entries = <WishSongEntryModel>[
        _seed(title: 'ドライフラワー', artist: '優里', priority: 10),
        _seed(title: 'Pretender', artist: 'Official髭男dism', priority: 8),
        _seed(title: '怪獣の花唄', artist: 'Vaundy', priority: 5),
      ];

  List<WishSongEntryModel> _entries;

  @override
  List<WishSongEntryModel> fetchAll() {
    return List<WishSongEntryModel>.from(_entries);
  }

  @override
  WishSongEntryModel add({
    required String title,
    required String artist,
    required int priority,
  }) {
    final DateTime now = DateTime.now();
    final String token = now.microsecondsSinceEpoch.toString();
    final String songId = 'song_$token';
    final String wishId = 'wish_$token';
    final WishSongEntryModel entry = WishSongEntryModel(
      song: SongModel(
        id: songId,
        title: title.trim(),
        artist: _nullableTrim(artist),
        normalizedTitle: SongTextNormalizer.normalizeForComparison(title),
        normalizedArtist: SongTextNormalizer.normalizeForComparison(artist),
        createdAt: now,
        updatedAt: now,
      ),
      wishSong: WishSongModel(id: wishId, songId: songId, priority: priority),
    );
    _entries = <WishSongEntryModel>[entry, ..._entries];
    return entry;
  }

  @override
  WishSongEntryModel update({
    required String wishSongId,
    required String title,
    required String artist,
    required int priority,
  }) {
    final WishSongEntryModel current = _entries.firstWhere(
      (WishSongEntryModel entry) => entry.wishSong.id == wishSongId,
    );
    final WishSongEntryModel updated = WishSongEntryModel(
      song: current.song.copyWith(
        title: title.trim(),
        artist: _nullableTrim(artist),
        normalizedTitle: SongTextNormalizer.normalizeForComparison(title),
        normalizedArtist: SongTextNormalizer.normalizeForComparison(artist),
        updatedAt: DateTime.now(),
      ),
      wishSong: current.wishSong.copyWith(priority: priority),
    );

    _entries = _entries
        .map(
          (WishSongEntryModel entry) =>
              entry.wishSong.id == wishSongId ? updated : entry,
        )
        .toList();
    return updated;
  }

  @override
  void delete(String wishSongId) {
    _entries = _entries
        .where((WishSongEntryModel entry) => entry.wishSong.id != wishSongId)
        .toList();
  }

  static WishSongEntryModel _seed({
    required String title,
    required String artist,
    required int priority,
  }) {
    final DateTime now = DateTime.now();
    final String songId = 'song_${title.hashCode}_${artist.hashCode}'
        .replaceAll('-', '_');
    return WishSongEntryModel(
      song: SongModel(
        id: songId,
        title: title,
        artist: artist,
        normalizedTitle: SongTextNormalizer.normalizeForComparison(title),
        normalizedArtist: SongTextNormalizer.normalizeForComparison(artist),
        createdAt: now,
        updatedAt: now,
      ),
      wishSong: WishSongModel(
        id: 'wish_$songId',
        songId: songId,
        priority: priority,
      ),
    );
  }

  String? _nullableTrim(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}
