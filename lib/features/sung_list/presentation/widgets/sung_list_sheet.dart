import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/score_formatter.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_sort_dropdown.dart';
import '../../domain/sung_list_sort_option.dart';
import '../../domain/sung_song_summary_model.dart';
import '../providers/sung_list_controller.dart';
import 'sung_song_detail_dialog.dart';
import 'sung_song_summary_card.dart';

class SungListSheet extends ConsumerStatefulWidget {
  const SungListSheet({super.key, required this.isVisible});

  final bool isVisible;

  @override
  ConsumerState<SungListSheet> createState() => _SungListSheetState();
}

class _SungListSheetState extends ConsumerState<SungListSheet> {
  late final TextEditingController _searchController;
  double _lastExtent = 0.58;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<SungSongSummaryModel> items = ref.watch(
      sungSongSummariesProvider,
    );
    final sungState = ref.watch(sungListControllerProvider);

    return Positioned.fill(
      child: IgnorePointer(
        ignoring: !widget.isVisible,
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          offset: widget.isVisible ? Offset.zero : const Offset(0, 1),
          child: NotificationListener<DraggableScrollableNotification>(
            onNotification: (DraggableScrollableNotification notification) {
              final bool isClosingSwipe =
                  notification.extent <= notification.minExtent + 0.005 &&
                  notification.extent < _lastExtent;
              _lastExtent = notification.extent;

              if (isClosingSwipe) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    ref.read(sungListControllerProvider.notifier).hideSheet();
                  }
                });
              }
              return false;
            },
            child: DraggableScrollableSheet(
              initialChildSize: 0.58,
              minChildSize: 0.58,
              maxChildSize: 0.94,
              snap: true,
              builder:
                  (BuildContext context, ScrollController scrollController) {
                    return DecoratedBox(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(34),
                        ),
                        border: Border(
                          top: BorderSide(color: Colors.black26),
                          left: BorderSide(color: Colors.black26),
                          right: BorderSide(color: Colors.black26),
                        ),
                      ),
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 118),
                        children: <Widget>[
                          Center(
                            child: Container(
                              width: 88,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: AppSearchField(
                                  hintText: '曲を探す...',
                                  controller: _searchController,
                                  onChanged: ref
                                      .read(sungListControllerProvider.notifier)
                                      .updateSearchQuery,
                                ),
                              ),
                              const SizedBox(width: 10),
                              AppSortDropdown<SungListSortOption>(
                                value: sungState.sortOption,
                                onChanged: (SungListSortOption? value) {
                                  if (value != null) {
                                    ref
                                        .read(
                                          sungListControllerProvider.notifier,
                                        )
                                        .updateSortOption(value);
                                  }
                                },
                                items: SungListSortOption.values.map((
                                  SungListSortOption option,
                                ) {
                                  return DropdownMenuItem<SungListSortOption>(
                                    value: option,
                                    child: Text(option.label),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(width: 8),
                              IconButton.filled(
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF7256B4),
                                ),
                                onPressed: ref
                                    .read(sungListControllerProvider.notifier)
                                    .toggleSortDirection,
                                icon: Icon(
                                  sungState.isAscending
                                      ? Icons.arrow_upward_rounded
                                      : Icons.arrow_downward_rounded,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  flex: 6,
                                  child: Text(
                                    '曲名',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    '歌った回数',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    '最高点',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final SungSongSummaryModel item
                              in items) ...<Widget>[
                            SungSongSummaryCard(
                              title: item.title,
                              countLabel: '${item.singCount}回',
                              highScoreLabel: ScoreFormatter.format(
                                item.highScore,
                              ),
                              onTap: () async {
                                await showDialog<void>(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return SungSongDetailDialog(
                                      songId: item.songId,
                                      title: item.title,
                                      artist: item.artist,
                                    );
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextButton(
                            onPressed: ref
                                .read(sungListControllerProvider.notifier)
                                .hideSheet,
                            child: const Text('一覧を閉じる'),
                          ),
                        ],
                      ),
                    );
                  },
            ),
          ),
        ),
      ),
    );
  }
}
