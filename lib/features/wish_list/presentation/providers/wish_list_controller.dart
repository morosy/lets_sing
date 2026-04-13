import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/repositories/in_memory_wish_song_repository.dart';
import '../../../../domain/models/wish_song_entry_model.dart';
import '../../../../domain/repositories/wish_song_repository.dart';
import '../../domain/wish_list_sort_option.dart';
import '../../domain/wish_list_state.dart';

final Provider<WishSongRepository> wishSongRepositoryProvider =
    Provider<WishSongRepository>((Ref ref) {
      return InMemoryWishSongRepository();
    });

final NotifierProvider<WishListController, WishListState>
wishListControllerProvider =
    NotifierProvider<WishListController, WishListState>(WishListController.new);

final Provider<List<WishSongEntryModel>> filteredWishSongsProvider =
    Provider<List<WishSongEntryModel>>((Ref ref) {
      final WishListState state = ref.watch(wishListControllerProvider);
      final String query = state.searchQuery.trim().toLowerCase();
      final List<WishSongEntryModel> entries = state.entries.where((
        WishSongEntryModel entry,
      ) {
        if (query.isEmpty) {
          return true;
        }
        return entry.song.title.toLowerCase().contains(query) ||
            (entry.song.artist ?? '').toLowerCase().contains(query);
      }).toList();

      entries.sort((WishSongEntryModel left, WishSongEntryModel right) {
        final int compareValue = switch (state.sortOption) {
          WishListSortOption.title => left.song.title.compareTo(
            right.song.title,
          ),
          WishListSortOption.artist => (left.song.artist ?? '').compareTo(
            right.song.artist ?? '',
          ),
          WishListSortOption.priority => left.wishSong.priority.compareTo(
            right.wishSong.priority,
          ),
        };
        return state.isAscending ? compareValue : -compareValue;
      });

      return entries;
    });

class WishListController extends Notifier<WishListState> {
  late final WishSongRepository _repository;

  @override
  WishListState build() {
    _repository = ref.watch(wishSongRepositoryProvider);
    return WishListState(entries: _repository.fetchAll());
  }

  void updateSearchQuery(String value) {
    state = state.copyWith(searchQuery: value);
  }

  void updateSortOption(WishListSortOption option) {
    state = state.copyWith(sortOption: option);
  }

  void toggleSortDirection() {
    state = state.copyWith(isAscending: !state.isAscending);
  }

  void updateBackToTopVisibility(bool visible) {
    state = state.copyWith(showBackToTop: visible);
  }

  void addSong({
    required String title,
    required String artist,
    required int priority,
  }) {
    final WishSongEntryModel entry = _repository.add(
      title: title,
      artist: artist,
      priority: priority,
    );
    state = state.copyWith(
      entries: <WishSongEntryModel>[entry, ...state.entries],
    );
  }

  void updateSong({
    required String wishSongId,
    required String title,
    required String artist,
    required int priority,
  }) {
    final WishSongEntryModel updated = _repository.update(
      wishSongId: wishSongId,
      title: title,
      artist: artist,
      priority: priority,
    );
    state = state.copyWith(
      entries: state.entries.map((WishSongEntryModel entry) {
        return entry.wishSong.id == wishSongId ? updated : entry;
      }).toList(),
    );
  }

  void deleteSong(String wishSongId) {
    _repository.delete(wishSongId);
    state = state.copyWith(
      entries: state.entries.where((WishSongEntryModel entry) {
        return entry.wishSong.id != wishSongId;
      }).toList(),
    );
  }
}
