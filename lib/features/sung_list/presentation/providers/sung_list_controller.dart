import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../data/repositories/in_memory_sing_result_repository.dart';
import '../../../../domain/enums/sung_source_type.dart';
import '../../../../domain/models/sing_result_entry_model.dart';
import '../../../../domain/repositories/sing_result_repository.dart';
import '../../domain/sung_list_sort_option.dart';
import '../../domain/sung_list_state.dart';
import '../../domain/sung_song_detail_row_model.dart';
import '../../domain/sung_song_summary_model.dart';

final Provider<SingResultRepository> singResultRepositoryProvider =
    Provider<SingResultRepository>((Ref ref) {
      return InMemorySingResultRepository();
    });

final NotifierProvider<SungListController, SungListState>
sungListControllerProvider =
    NotifierProvider<SungListController, SungListState>(SungListController.new);

final Provider<List<SungSongSummaryModel>> sungSongSummariesProvider =
    Provider<List<SungSongSummaryModel>>((Ref ref) {
      final SungListState state = ref.watch(sungListControllerProvider);
      final Map<String, List<SingResultEntryModel>> grouped =
          <String, List<SingResultEntryModel>>{};

      for (final SingResultEntryModel entry in state.entries) {
        final List<SingResultEntryModel> group = grouped.putIfAbsent(
          entry.song.id,
          () => <SingResultEntryModel>[],
        );
        group.add(entry);
      }

      final String query = state.searchQuery.trim().toLowerCase();
      final List<SungSongSummaryModel> summaries = grouped.entries
          .map((MapEntry<String, List<SingResultEntryModel>> group) {
            final List<SingResultEntryModel> entries = group.value;
            final SingResultEntryModel first = entries.first;
            final double highScore = entries
                .map((SingResultEntryModel item) => item.singResult.score)
                .reduce((double left, double right) {
                  return left > right ? left : right;
                });
            return SungSongSummaryModel(
              songId: group.key,
              title: first.song.title,
              artist: first.song.artist ?? '',
              singCount: entries.length,
              highScore: highScore,
            );
          })
          .where((SungSongSummaryModel summary) {
            if (query.isEmpty) {
              return true;
            }
            return summary.title.toLowerCase().contains(query) ||
                summary.artist.toLowerCase().contains(query);
          })
          .toList();

      summaries.sort((SungSongSummaryModel left, SungSongSummaryModel right) {
        final int compareValue = switch (state.sortOption) {
          SungListSortOption.title => left.title.compareTo(right.title),
          SungListSortOption.count => left.singCount.compareTo(right.singCount),
          SungListSortOption.highScore => left.highScore.compareTo(
            right.highScore,
          ),
        };

        return state.isAscending ? compareValue : -compareValue;
      });

      return summaries;
    });

final sungSongHistoryProvider =
    Provider.family<List<SungSongDetailRowModel>, String>((
      Ref ref,
      String songId,
    ) {
      final SungListState state = ref.watch(sungListControllerProvider);
      final List<SingResultEntryModel> entries =
          state.entries
              .where((SingResultEntryModel entry) => entry.song.id == songId)
              .toList()
            ..sort((SingResultEntryModel left, SingResultEntryModel right) {
              return right.singResult.score.compareTo(left.singResult.score);
            });

      return entries.asMap().entries.map((
        MapEntry<int, SingResultEntryModel> entry,
      ) {
        return SungSongDetailRowModel(
          rank: entry.key + 1,
          dateLabel: DateFormatter.yyyyMmDd(entry.value.singResult.sungAt),
          score: entry.value.singResult.score,
        );
      }).toList();
    });

class SungListController extends Notifier<SungListState> {
  late final SingResultRepository _repository;

  @override
  SungListState build() {
    _repository = ref.watch(singResultRepositoryProvider);
    return SungListState(entries: _repository.fetchAll());
  }

  void updateSearchQuery(String value) {
    state = state.copyWith(searchQuery: value);
  }

  void updateSortOption(SungListSortOption option) {
    state = state.copyWith(sortOption: option);
  }

  void toggleSortDirection() {
    state = state.copyWith(isAscending: !state.isAscending);
  }

  void showSheet() {
    state = state.copyWith(isSheetVisible: true);
  }

  void hideSheet() {
    state = state.copyWith(isSheetVisible: false);
  }

  void addResult({
    required String title,
    String? artist,
    required double score,
    DateTime? sungAt,
    SungSourceType sourceType = SungSourceType.manual,
    String? imagePath,
    String? rawOcrText,
    String? selectedSongId,
    bool createNewSong = false,
  }) {
    final SingResultEntryModel entry = _repository.save(
      title: title,
      artist: artist,
      score: score,
      sungAt: sungAt ?? DateTime.now(),
      sourceType: sourceType,
      imagePath: imagePath,
      rawOcrText: rawOcrText,
      selectedSongId: selectedSongId,
      createNewSong: createNewSong,
    );
    state = state.copyWith(
      entries: <SingResultEntryModel>[entry, ...state.entries],
    );
  }
}
