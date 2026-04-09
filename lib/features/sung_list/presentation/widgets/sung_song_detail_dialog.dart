import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/score_formatter.dart';
import '../../../../core/widgets/app_dialog_shell.dart';
import '../../domain/sung_song_detail_row_model.dart';
import '../providers/sung_list_controller.dart';

class SungSongDetailDialog extends ConsumerWidget {
  const SungSongDetailDialog({
    super.key,
    required this.songId,
    required this.title,
    required this.artist,
  });

  final String songId;
  final String title;
  final String artist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<SungSongDetailRowModel> rows = ref.watch(
      sungSongHistoryProvider(songId),
    );

    return AppDialogShell(
      title: '',
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          Text(
            artist.isEmpty ? 'アーティスト未設定' : artist,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              const Expanded(child: SizedBox.shrink()),
              Expanded(
                child: Text(
                  '歌った日',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Expanded(
                child: Text(
                  '点数',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 220,
            child: ListView.separated(
              itemCount: rows.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (BuildContext context, int index) {
                final SungSongDetailRowModel row = rows[index];
                return Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${row.rank}位',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        row.dateLabel,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        ScoreFormatter.format(row.score),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('閉じる'),
          ),
        ],
      ),
    );
  }
}
