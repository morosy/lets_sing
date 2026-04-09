import '../../../../domain/models/sing_result_entry_model.dart';
import 'sung_list_sort_option.dart';

class SungListState {
  const SungListState({
    required this.entries,
    this.searchQuery = '',
    this.sortOption = SungListSortOption.title,
    this.isAscending = true,
    this.isSheetVisible = false,
  });

  final List<SingResultEntryModel> entries;
  final String searchQuery;
  final SungListSortOption sortOption;
  final bool isAscending;
  final bool isSheetVisible;

  SungListState copyWith({
    List<SingResultEntryModel>? entries,
    String? searchQuery,
    SungListSortOption? sortOption,
    bool? isAscending,
    bool? isSheetVisible,
  }) {
    return SungListState(
      entries: entries ?? this.entries,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOption: sortOption ?? this.sortOption,
      isAscending: isAscending ?? this.isAscending,
      isSheetVisible: isSheetVisible ?? this.isSheetVisible,
    );
  }
}
