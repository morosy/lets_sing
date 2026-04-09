import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_dialog_shell.dart';
import '../../../../core/widgets/app_labeled_text_field.dart';
import '../../../../domain/models/wish_song_entry_model.dart';
import '../../domain/wish_song_form_validator.dart';
import '../providers/wish_list_controller.dart';

class WishSongFormDialog extends ConsumerStatefulWidget {
  const WishSongFormDialog.create({super.key}) : entry = null, isEdit = false;

  const WishSongFormDialog.edit({super.key, required this.entry})
    : isEdit = true;

  final WishSongEntryModel? entry;
  final bool isEdit;

  @override
  ConsumerState<WishSongFormDialog> createState() => _WishSongFormDialogState();
}

class _WishSongFormDialogState extends ConsumerState<WishSongFormDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _artistController;
  double _priority = 5;
  String? _titleError;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.entry?.song.title ?? '',
    );
    _artistController = TextEditingController(
      text: widget.entry?.song.artist ?? '',
    );
    _priority = (widget.entry?.wishSong.priority ?? 5).toDouble();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppDialogShell(
      title: widget.isEdit ? '歌いたい曲を編集' : '歌いたい曲を追加',
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppLabeledTextField(
            label: '曲名',
            controller: _titleController,
            hintText: '曲名',
            errorText: _titleError,
          ),
          AppLabeledTextField(
            label: 'アーティスト名',
            controller: _artistController,
            hintText: 'アーティスト名',
          ),
          Text('優先度', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Slider(
            value: _priority,
            min: 1,
            max: 10,
            divisions: 9,
            label: _priority.round().toString(),
            onChanged: (double value) {
              setState(() {
                _priority = value;
              });
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: <Widget>[
                Text('1', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                Text('10', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _submit,
            child: Text(widget.isEdit ? '更新' : '追加'),
          ),
          if (widget.isEdit) ...<Widget>[
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                ref
                    .read(wishListControllerProvider.notifier)
                    .deleteSong(widget.entry!.wishSong.id);
                Navigator.of(context).pop();
              },
              child: const Text('削除'),
            ),
          ],
        ],
      ),
    );
  }

  void _submit() {
    setState(() {
      _titleError = WishSongFormValidator.validateTitle(_titleController.text);
    });

    if (_titleError != null) {
      return;
    }

    final controller = ref.read(wishListControllerProvider.notifier);
    if (widget.isEdit) {
      controller.updateSong(
        wishSongId: widget.entry!.wishSong.id,
        title: _titleController.text,
        artist: _artistController.text,
        priority: _priority.round(),
      );
    } else {
      controller.addSong(
        title: _titleController.text,
        artist: _artistController.text,
        priority: _priority.round(),
      );
    }
    Navigator.of(context).pop();
  }
}
