import 'song_model.dart';
import 'wish_song_model.dart';

class WishSongEntryModel {
  const WishSongEntryModel({required this.song, required this.wishSong});

  final SongModel song;
  final WishSongModel wishSong;
}
