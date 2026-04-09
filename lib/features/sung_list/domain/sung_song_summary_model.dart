class SungSongSummaryModel {
  const SungSongSummaryModel({
    required this.songId,
    required this.title,
    required this.artist,
    required this.singCount,
    required this.highScore,
  });

  final String songId;
  final String title;
  final String artist;
  final int singCount;
  final double highScore;
}
