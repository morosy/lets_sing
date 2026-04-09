import 'sing_result_model.dart';
import 'song_model.dart';

class SingResultEntryModel {
  const SingResultEntryModel({required this.song, required this.singResult});

  final SongModel song;
  final SingResultModel singResult;
}
