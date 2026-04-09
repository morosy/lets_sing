import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_sort_dropdown.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../../../../domain/models/wish_song_entry_model.dart';
import '../../domain/wish_list_sort_option.dart';
import '../providers/wish_list_controller.dart';
import '../widgets/wish_song_card.dart';
import '../widgets/wish_song_form_dialog.dart';

class WishListPage extends ConsumerStatefulWidget {
  const WishListPage({super.key});

  @override
  ConsumerState<WishListPage> createState() => _WishListPageState();
}

class _WishListPageState extends ConsumerState<WishListPage> {
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_handleScroll);
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<WishSongEntryModel> items = ref.watch(filteredWishSongsProvider);
    final wishState = ref.watch(wishListControllerProvider);

    return SafeArea(
      child: Stack(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 188),
            child: Column(
              children: <Widget>[
                Text(
                  '歌いたいリスト',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: AppSearchField(
                        hintText: '検索',
                        controller: _searchController,
                        onChanged: ref
                            .read(wishListControllerProvider.notifier)
                            .updateSearchQuery,
                      ),
                    ),
                    const SizedBox(width: 10),
                    AppSortDropdown<WishListSortOption>(
                      value: wishState.sortOption,
                      width: 134,
                      onChanged: (WishListSortOption? value) {
                        if (value != null) {
                          ref
                              .read(wishListControllerProvider.notifier)
                              .updateSortOption(value);
                        }
                      },
                      items: WishListSortOption.values.map((
                        WishListSortOption option,
                      ) {
                        return DropdownMenuItem<WishListSortOption>(
                          value: option,
                          child: Text(option.label),
                        );
                      }).toList(),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: ref
                          .read(wishListControllerProvider.notifier)
                          .toggleSortDirection,
                      icon: Icon(
                        wishState.isAscending
                            ? Icons.arrow_upward_rounded
                            : Icons.arrow_downward_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 5,
                      child: Text(
                        '曲名',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Text(
                        'アーティスト名',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        '優先度',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.separated(
                    controller: _scrollController,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int index) {
                      final WishSongEntryModel item = items[index];
                      return WishSongCard(
                        title: item.song.title,
                        artist: item.song.artist,
                        priority: item.wishSong.priority,
                        onTap: () async {
                          await showDialog<void>(
                            context: context,
                            builder: (BuildContext context) {
                              return WishSongFormDialog.edit(entry: item);
                            },
                          );
                        },
                        onDelete: () {
                          ref
                              .read(wishListControllerProvider.notifier)
                              .deleteSong(item.wishSong.id);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 104,
            child: PrimaryActionButton(
              label: '曲を追加する',
              onPressed: () async {
                await showDialog<void>(
                  context: context,
                  builder: (BuildContext context) {
                    return const WishSongFormDialog.create();
                  },
                );
              },
              icon: Icons.edit_outlined,
            ),
          ),
          if (wishState.showBackToTop)
            Positioned(
              right: 24,
              bottom: 190,
              child: FloatingActionButton.small(
                onPressed: () {
                  _scrollController.animateTo(
                    0,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                  );
                },
                child: const Icon(Icons.arrow_upward_rounded),
              ),
            ),
        ],
      ),
    );
  }

  void _handleScroll() {
    ref
        .read(wishListControllerProvider.notifier)
        .updateBackToTopVisibility(_scrollController.offset > 180);
  }
}
