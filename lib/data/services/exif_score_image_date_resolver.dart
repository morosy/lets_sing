import 'dart:io';

import 'package:exif/exif.dart';

import '../../domain/services/score_image_date_resolver.dart';

class ExifScoreImageDateResolver implements ScoreImageDateResolver {
  const ExifScoreImageDateResolver();

  @override
  Future<DateTime> resolveDate(String imagePath) async {
    try {
      final List<int> bytes = await File(imagePath).readAsBytes();
      final Map<String, IfdTag> data = await readExifFromBytes(bytes);
      final String? rawValue =
          data['EXIF DateTimeOriginal']?.printable ??
          data['Image DateTime']?.printable;
      final DateTime? parsed = _parseExifDate(rawValue);
      return parsed ?? DateTime.now();
    } catch (_) {
      return DateTime.now();
    }
  }

  DateTime? _parseExifDate(String? rawValue) {
    if (rawValue == null || rawValue.trim().isEmpty) {
      return null;
    }

    final String cleaned = rawValue.replaceAll('"', '').trim();
    final Match? match = RegExp(
      r'^(\d{4}):(\d{2}):(\d{2}) (\d{2}):(\d{2}):(\d{2})$',
    ).firstMatch(cleaned);
    if (match == null) {
      return null;
    }

    return DateTime(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
      int.parse(match.group(4)!),
      int.parse(match.group(5)!),
      int.parse(match.group(6)!),
    );
  }
}
