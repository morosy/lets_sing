import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/services/exif_score_image_date_resolver.dart';
import '../../../../data/services/gallery_image_picker_service.dart';
import '../../../../data/services/stub_score_image_text_extractor.dart';
import '../../../../domain/models/song_suggestion_model.dart';
import '../../../../domain/services/score_image_date_resolver.dart';
import '../../../../domain/services/score_image_text_extractor.dart';
import '../../application/services/sung_import_flow_service.dart';
import 'sung_list_controller.dart';

final Provider<ScoreImageDateResolver> scoreImageDateResolverProvider =
    Provider<ScoreImageDateResolver>((Ref ref) {
      return const ExifScoreImageDateResolver();
    });

final Provider<ScoreImageTextExtractor> scoreImageTextExtractorProvider =
    Provider<ScoreImageTextExtractor>((Ref ref) {
      return const StubScoreImageTextExtractor();
    });

final Provider<GalleryImagePickerService> galleryImagePickerServiceProvider =
    Provider<GalleryImagePickerService>((Ref ref) {
      return GalleryImagePickerService(
        dateResolver: ref.watch(scoreImageDateResolverProvider),
      );
    });

final Provider<SungImportFlowService> sungImportFlowServiceProvider =
    Provider<SungImportFlowService>((Ref ref) {
      return SungImportFlowService(
        textExtractor: ref.watch(scoreImageTextExtractorProvider),
      );
    });

final songSuggestionsProvider =
    Provider.family<List<SongSuggestionModel>, ({String title, String artist})>(
      (Ref ref, ({String title, String artist}) query) {
        return ref
            .watch(singResultRepositoryProvider)
            .suggestSongs(title: query.title, artist: query.artist);
      },
    );
