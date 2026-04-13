import '../models/score_image_extract_result_model.dart';

abstract class ScoreImageTextExtractor {
  Future<ScoreImageExtractResultModel> extract({required String imagePath});
}
