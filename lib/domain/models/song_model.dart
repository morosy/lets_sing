class SongModel {
  const SongModel({
    required this.id,
    required this.title,
    required this.artist,
  });

  final String id;
  final String title;
  final String artist;

  SongModel copyWith({String? id, String? title, String? artist}) {
    return SongModel(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
    );
  }
}
