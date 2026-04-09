import '../models/sing_result_entry_model.dart';

abstract class SingResultRepository {
  List<SingResultEntryModel> fetchAll();

  SingResultEntryModel add({
    required String title,
    required String artist,
    required double score,
  });
}
