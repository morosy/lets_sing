class SongModel {
  const SongModel({
    required this.id,
    required this.title,
    this.artist,
    required this.normalizedTitle,
    this.normalizedArtist,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String? artist;
  final String normalizedTitle;
  final String? normalizedArtist;
  final DateTime createdAt;
  final DateTime updatedAt;

  SongModel copyWith({
    String? id,
    String? title,
    String? artist,
    String? normalizedTitle,
    String? normalizedArtist,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SongModel(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      normalizedTitle: normalizedTitle ?? this.normalizedTitle,
      normalizedArtist: normalizedArtist ?? this.normalizedArtist,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
