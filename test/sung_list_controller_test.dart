import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lets_sing/features/sung_list/domain/sung_list_sort_option.dart';
import 'package:lets_sing/features/sung_list/presentation/providers/sung_list_controller.dart';

void main() {
  test('sung list aggregates by title and can search', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final SungListController controller = container.read(
      sungListControllerProvider.notifier,
    );

    controller.updateSearchQuery('マリー');
    final summaries = container.read(sungSongSummariesProvider);

    expect(summaries.length, 1);
    expect(summaries.first.singCount, 2);
  });

  test('sung list sorts by high score descending', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final SungListController controller = container.read(
      sungListControllerProvider.notifier,
    );

    controller.updateSortOption(SungListSortOption.highScore);
    controller.toggleSortDirection();

    final summaries = container.read(sungSongSummariesProvider);
    expect(summaries.first.title, '残酷な天使のテーゼ');
  });

  test('manual add creates a new result entry', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final SungListController controller = container.read(
      sungListControllerProvider.notifier,
    );

    controller.addResult(title: '新しい歌', artist: '歌手', score: 88.8);

    final firstEntry = container.read(sungListControllerProvider).entries.first;
    expect(firstEntry.song.title, '新しい歌');
    expect(firstEntry.singResult.score, 88.8);
  });

  test('exact title save reuses existing song id', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final SungListController controller = container.read(
      sungListControllerProvider.notifier,
    );
    final String existingSongId = container
        .read(sungListControllerProvider)
        .entries
        .first
        .song
        .id;

    controller.addResult(title: '残酷な天使のテーゼ', artist: '別アーティスト名', score: 89.5);

    final String savedSongId = container
        .read(sungListControllerProvider)
        .entries
        .first
        .song
        .id;
    expect(savedSongId, existingSongId);
  });
}
