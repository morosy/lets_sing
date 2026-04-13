import '../enums/sung_source_type.dart';

class SingResultModel {
  const SingResultModel({
    required this.id,
    required this.songId,
    required this.score,
    required this.sungAt,
    required this.sourceType,
    this.imagePath,
    this.rawOcrText,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String songId;
  final double score;
  final DateTime sungAt;
  final SungSourceType sourceType;
  final String? imagePath;
  final String? rawOcrText;
  final DateTime createdAt;
  final DateTime updatedAt;

  SingResultModel copyWith({
    String? id,
    String? songId,
    double? score,
    DateTime? sungAt,
    SungSourceType? sourceType,
    String? imagePath,
    String? rawOcrText,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SingResultModel(
      id: id ?? this.id,
      songId: songId ?? this.songId,
      score: score ?? this.score,
      sungAt: sungAt ?? this.sungAt,
      sourceType: sourceType ?? this.sourceType,
      imagePath: imagePath ?? this.imagePath,
      rawOcrText: rawOcrText ?? this.rawOcrText,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
