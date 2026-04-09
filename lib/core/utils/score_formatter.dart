class ScoreFormatter {
  const ScoreFormatter._();

  static String format(double score) {
    return '${score.toStringAsFixed(3)}点';
  }
}
