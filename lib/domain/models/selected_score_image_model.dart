import '../enums/sung_source_type.dart';

class SelectedScoreImageModel {
  const SelectedScoreImageModel({
    required this.imagePath,
    required this.sourceType,
    required this.capturedAt,
  });

  final String imagePath;
  final SungSourceType sourceType;
  final DateTime capturedAt;
}
