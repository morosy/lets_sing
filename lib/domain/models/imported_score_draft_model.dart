import '../enums/sung_source_type.dart';

class ImportedScoreDraftModel {
  const ImportedScoreDraftModel({
    required this.imagePath,
    required this.sourceType,
    required this.capturedAt,
    this.title,
    this.artist,
    this.score,
    this.rawOcrText,
  });

  final String imagePath;
  final SungSourceType sourceType;
  final DateTime capturedAt;
  final String? title;
  final String? artist;
  final double? score;
  final String? rawOcrText;

  bool get hasRequiredFields {
    return (title?.trim().isNotEmpty ?? false) && score != null;
  }

  ImportedScoreDraftModel copyWith({
    String? imagePath,
    SungSourceType? sourceType,
    DateTime? capturedAt,
    String? title,
    String? artist,
    double? score,
    String? rawOcrText,
  }) {
    return ImportedScoreDraftModel(
      imagePath: imagePath ?? this.imagePath,
      sourceType: sourceType ?? this.sourceType,
      capturedAt: capturedAt ?? this.capturedAt,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      score: score ?? this.score,
      rawOcrText: rawOcrText ?? this.rawOcrText,
    );
  }
}
