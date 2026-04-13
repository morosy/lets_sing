import '../enums/song_suggestion_reason.dart';

class SongSuggestionModel {
  const SongSuggestionModel({
    required this.songId,
    required this.title,
    this.artist,
    required this.matchReason,
  });

  final String songId;
  final String title;
  final String? artist;
  final SongSuggestionReason matchReason;
}
