import 'package:file_picker/file_picker.dart';

import '../../domain/enums/sung_source_type.dart';
import '../../domain/models/selected_score_image_model.dart';
import '../../domain/services/score_image_date_resolver.dart';

class GalleryImagePickerService {
  const GalleryImagePickerService({required this.dateResolver});

  final ScoreImageDateResolver dateResolver;

  Future<SelectedScoreImageModel?> pickImage() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) {
      return null;
    }

    final String? imagePath = result.files.single.path;
    if (imagePath == null || imagePath.isEmpty) {
      return null;
    }

    final DateTime capturedAt = await dateResolver.resolveDate(imagePath);
    return SelectedScoreImageModel(
      imagePath: imagePath,
      sourceType: SungSourceType.gallery,
      capturedAt: capturedAt,
    );
  }
}
