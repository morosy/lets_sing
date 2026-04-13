import '../../../../domain/models/imported_score_draft_model.dart';
import '../../../../domain/models/score_image_extract_result_model.dart';
import '../../../../domain/models/selected_score_image_model.dart';
import '../../../../domain/services/score_image_text_extractor.dart';

class SungImportFlowService {
  const SungImportFlowService({required this.textExtractor});

  final ScoreImageTextExtractor textExtractor;

  Future<ImportedScoreDraftModel> buildDraft({
    required SelectedScoreImageModel selection,
  }) async {
    final ScoreImageExtractResultModel extracted = await textExtractor.extract(
      imagePath: selection.imagePath,
    );

    return ImportedScoreDraftModel(
      imagePath: selection.imagePath,
      sourceType: selection.sourceType,
      capturedAt: selection.capturedAt,
      title: extracted.title,
      artist: extracted.artist,
      score: extracted.score,
      rawOcrText: extracted.rawText,
    );
  }
}
