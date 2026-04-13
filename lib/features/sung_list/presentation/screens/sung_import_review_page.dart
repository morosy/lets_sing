import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_labeled_text_field.dart';
import '../../../../domain/enums/song_suggestion_reason.dart';
import '../../../../domain/models/imported_score_draft_model.dart';
import '../../../../domain/models/song_suggestion_model.dart';
import '../../domain/sing_result_form_validator.dart';
import '../providers/sung_import_providers.dart';
import '../providers/sung_list_controller.dart';
import '../widgets/sung_manual_add_dialog.dart';

class SungImportReviewPage extends ConsumerStatefulWidget {
  const SungImportReviewPage({super.key, required this.draft});

  final ImportedScoreDraftModel draft;

  @override
  ConsumerState<SungImportReviewPage> createState() =>
      _SungImportReviewPageState();
}

class _SungImportReviewPageState extends ConsumerState<SungImportReviewPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _artistController;
  late final TextEditingController _scoreController;
  late DateTime _capturedAt;
  String? _titleError;
  String? _scoreError;
  String? _selectedSongId;
  bool _createNewSong = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.draft.title ?? '');
    _artistController = TextEditingController(text: widget.draft.artist ?? '');
    _scoreController = TextEditingController(
      text: widget.draft.score?.toString() ?? '',
    );
    _capturedAt = widget.draft.capturedAt;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<SongSuggestionModel> suggestions = ref.watch(
      songSuggestionsProvider((
        title: _titleController.text,
        artist: _artistController.text,
      )),
    );
    final String? effectiveSelectedSongId = _createNewSong
        ? null
        : _selectedSongId ?? _defaultSuggestedSongId(suggestions);

    return Scaffold(
      appBar: AppBar(title: const Text('採点結果を確認')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.file(
                  File(widget.draft.imagePath),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return const ColoredBox(
                      color: Color(0xFFF1F1F1),
                      child: Center(child: Icon(Icons.broken_image_outlined)),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFF7F1E6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD7B87B)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.draft.sourceType.name == 'camera'
                          ? '撮影画像'
                          : 'フォルダ画像',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '取得日時: ${DateFormatter.yyyyMmDdHm(_capturedAt)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if ((widget.draft.rawOcrText ?? '').isNotEmpty) ...<Widget>[
                      const SizedBox(height: 8),
                      Text(
                        'OCR stub: ${widget.draft.rawOcrText}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (!widget.draft.hasRequiredFields)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF2F2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE4A7A7)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      '採点結果から必要な情報を取得できませんでした。手動で入力してください。',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _openManualFallback,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('手動入力を開く'),
                    ),
                  ],
                ),
              ),
            if (!widget.draft.hasRequiredFields) const SizedBox(height: 18),
            AppLabeledTextField(
              label: '曲名',
              controller: _titleController,
              hintText: '曲名',
              errorText: _titleError,
              onChanged: (_) {
                setState(() {
                  _titleError = null;
                });
              },
            ),
            AppLabeledTextField(
              label: 'アーティスト名',
              controller: _artistController,
              hintText: 'アーティスト名',
              onChanged: (_) {
                setState(() {});
              },
            ),
            AppLabeledTextField(
              label: '得点',
              controller: _scoreController,
              hintText: '得点',
              errorText: _scoreError,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) {
                setState(() {
                  _scoreError = null;
                });
              },
            ),
            Text(
              '日付',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _editCapturedAt,
              icon: const Icon(Icons.event_outlined),
              label: Text(DateFormatter.yyyyMmDdHm(_capturedAt)),
            ),
            const SizedBox(height: 24),
            if (suggestions.isNotEmpty) ...<Widget>[
              Text(
                '既存曲候補',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              for (final SongSuggestionModel suggestion
                  in suggestions) ...<Widget>[
                Card(
                  child: ListTile(
                    onTap: () => _applySuggestion(suggestion),
                    leading: Icon(
                      effectiveSelectedSongId == suggestion.songId
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                    ),
                    title: Text(suggestion.title),
                    subtitle: Text(
                      '${suggestion.artist ?? 'アーティスト未設定'} ・ ${suggestion.matchReason.label}',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _createNewSong = true;
                    _selectedSongId = null;
                  });
                },
                icon: Icon(
                  _createNewSong
                      ? Icons.check_circle_outline
                      : Icons.add_circle_outline,
                ),
                label: const Text('候補を使わず新しい曲として保存する'),
              ),
              const SizedBox(height: 20),
            ],
            FilledButton(
              onPressed: () => _save(effectiveSelectedSongId),
              child: const Text('保存する'),
            ),
          ],
        ),
      ),
    );
  }

  String? _defaultSuggestedSongId(List<SongSuggestionModel> suggestions) {
    for (final SongSuggestionModel suggestion in suggestions) {
      if (suggestion.matchReason == SongSuggestionReason.exactTitle) {
        return suggestion.songId;
      }
    }
    return null;
  }

  void _applySuggestion(SongSuggestionModel suggestion) {
    setState(() {
      _selectedSongId = suggestion.songId;
      _createNewSong = false;
      _titleController.text = suggestion.title;
      _artistController.text = suggestion.artist ?? '';
    });
  }

  Future<void> _editCapturedAt() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _capturedAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate == null || !mounted) {
      return;
    }

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_capturedAt),
    );
    if (pickedTime == null || !mounted) {
      return;
    }

    setState(() {
      _capturedAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  Future<void> _openManualFallback() async {
    final bool? saved = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return SungManualAddDialog(
          dialogTitle: '手動で入力',
          submitLabel: '保存',
          initialTitle: _titleController.text,
          initialArtist: _artistController.text,
          initialScoreText: _scoreController.text,
          initialSungAt: _capturedAt,
          sourceType: widget.draft.sourceType,
          imagePath: widget.draft.imagePath,
          rawOcrText: widget.draft.rawOcrText,
        );
      },
    );
    if (saved == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  void _save(String? effectiveSelectedSongId) {
    setState(() {
      _titleError = SingResultFormValidator.validateTitle(
        _titleController.text,
      );
      _scoreError = SingResultFormValidator.validateScore(
        _scoreController.text,
      );
    });

    if (_titleError != null || _scoreError != null) {
      return;
    }

    ref
        .read(sungListControllerProvider.notifier)
        .addResult(
          title: _titleController.text,
          artist: _artistController.text,
          score: double.parse(_scoreController.text),
          sungAt: _capturedAt,
          sourceType: widget.draft.sourceType,
          imagePath: widget.draft.imagePath,
          rawOcrText: widget.draft.rawOcrText,
          selectedSongId: effectiveSelectedSongId,
          createNewSong: _createNewSong,
        );
    ref.read(sungListControllerProvider.notifier).showSheet();
    Navigator.of(context).pop(true);
  }
}
