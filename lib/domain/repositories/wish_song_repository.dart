import '../models/wish_song_entry_model.dart';

abstract class WishSongRepository {
  List<WishSongEntryModel> fetchAll();

  WishSongEntryModel add({
    required String title,
    required String artist,
    required int priority,
  });

  WishSongEntryModel update({
    required String wishSongId,
    required String title,
    required String artist,
    required int priority,
  });

  void delete(String wishSongId);
}
