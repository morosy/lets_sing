import '../enums/sung_source_type.dart';
import '../models/sing_result_entry_model.dart';
import '../models/song_suggestion_model.dart';

abstract class SingResultRepository {
  List<SingResultEntryModel> fetchAll();

  List<SongSuggestionModel> suggestSongs({
    required String title,
    String? artist,
  });

  SingResultEntryModel save({
    required String title,
    String? artist,
    required double score,
    required DateTime sungAt,
    required SungSourceType sourceType,
    String? imagePath,
    String? rawOcrText,
    String? selectedSongId,
    bool createNewSong = false,
  });
}
