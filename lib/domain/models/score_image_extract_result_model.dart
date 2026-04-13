class ScoreImageExtractResultModel {
  const ScoreImageExtractResultModel({
    this.title,
    this.artist,
    this.score,
    required this.rawText,
  });

  final String? title;
  final String? artist;
  final double? score;
  final String rawText;
}
