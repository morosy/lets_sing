class WishSongModel {
  const WishSongModel({
    required this.id,
    required this.songId,
    required this.priority,
  });

  final String id;
  final String songId;
  final int priority;

  WishSongModel copyWith({String? id, String? songId, int? priority}) {
    return WishSongModel(
      id: id ?? this.id,
      songId: songId ?? this.songId,
      priority: priority ?? this.priority,
    );
  }
}
