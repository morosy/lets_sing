import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lets_sing/features/wish_list/domain/wish_list_sort_option.dart';
import 'package:lets_sing/features/wish_list/presentation/providers/wish_list_controller.dart';

void main() {
  test('wish list sorts by priority descending', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    container
        .read(wishListControllerProvider.notifier)
        .updateSortOption(WishListSortOption.priority);
    container.read(wishListControllerProvider.notifier).toggleSortDirection();

    final titles = container
        .read(filteredWishSongsProvider)
        .map((entry) => entry.song.title)
        .toList();

    expect(titles.first, 'ドライフラワー');
  });

  test('wish list supports add update delete', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(wishListControllerProvider.notifier);

    controller.addSong(title: '新曲', artist: 'テスト', priority: 7);

    final added = container.read(wishListControllerProvider).entries.first;
    expect(added.song.title, '新曲');

    controller.updateSong(
      wishSongId: added.wishSong.id,
      title: '更新曲',
      artist: '更新',
      priority: 9,
    );

    final updated = container.read(wishListControllerProvider).entries.first;
    expect(updated.song.title, '更新曲');

    controller.deleteSong(updated.wishSong.id);
    expect(
      container
          .read(wishListControllerProvider)
          .entries
          .any((entry) => entry.wishSong.id == updated.wishSong.id),
      isFalse,
    );
  });
}
