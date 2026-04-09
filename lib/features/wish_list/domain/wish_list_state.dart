import '../../../../domain/models/wish_song_entry_model.dart';
import 'wish_list_sort_option.dart';

class WishListState {
  const WishListState({
    required this.entries,
    this.searchQuery = '',
    this.sortOption = WishListSortOption.artist,
    this.isAscending = true,
    this.showBackToTop = false,
  });

  final List<WishSongEntryModel> entries;
  final String searchQuery;
  final WishListSortOption sortOption;
  final bool isAscending;
  final bool showBackToTop;

  WishListState copyWith({
    List<WishSongEntryModel>? entries,
    String? searchQuery,
    WishListSortOption? sortOption,
    bool? isAscending,
    bool? showBackToTop,
  }) {
    return WishListState(
      entries: entries ?? this.entries,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOption: sortOption ?? this.sortOption,
      isAscending: isAscending ?? this.isAscending,
      showBackToTop: showBackToTop ?? this.showBackToTop,
    );
  }
}
