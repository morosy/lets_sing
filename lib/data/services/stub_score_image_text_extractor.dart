import '../../core/utils/song_text_normalizer.dart';
import '../../domain/models/score_image_extract_result_model.dart';
import '../../domain/services/score_image_text_extractor.dart';

class StubScoreImageTextExtractor implements ScoreImageTextExtractor {
  const StubScoreImageTextExtractor();

  @override
  Future<ScoreImageExtractResultModel> extract({
    required String imagePath,
  }) async {
    final String fileName = imagePath.replaceAll('\\', '/').split('/').last;
    final String stem = fileName.contains('.')
        ? fileName.substring(0, fileName.lastIndexOf('.'))
        : fileName;
    final String normalizedStem = SongTextNormalizer.normalizeForDisplaySearch(
      stem,
    );

    final double? score = _extractScore(normalizedStem);
    String? title;
    String? artist;

    if (!_looksLikeCameraFile(stem)) {
      final List<String> parts = normalizedStem.split(RegExp(r'[\s_-]+')).where(
        (String value) {
          if (value.isEmpty) {
            return false;
          }
          if (double.tryParse(value) != null) {
            return false;
          }
          return !RegExp(r'^\d{6,}$').hasMatch(value);
        },
      ).toList();
      if (parts.isNotEmpty) {
        title = parts.first;
      }
      if (parts.length > 1) {
        artist = parts[1];
      }
    }

    return ScoreImageExtractResultModel(
      title: title,
      artist: artist,
      score: score,
      rawText: stem,
    );
  }

  double? _extractScore(String input) {
    final Match? match = RegExp(r'(\d{1,3}(?:\.\d+)?)').firstMatch(input);
    if (match == null) {
      return null;
    }
    return double.tryParse(match.group(1)!);
  }

  bool _looksLikeCameraFile(String stem) {
    final String lower = stem.toLowerCase();
    return lower.startsWith('img_') ||
        lower.startsWith('pxl_') ||
        lower.startsWith('dsc') ||
        RegExp(r'^\d{8}_\d{6}$').hasMatch(lower);
  }
}
