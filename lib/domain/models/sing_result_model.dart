class SingResultModel {
  const SingResultModel({
    required this.id,
    required this.songId,
    required this.score,
    required this.createdAt,
  });

  final String id;
  final String songId;
  final double score;
  final DateTime createdAt;
}
