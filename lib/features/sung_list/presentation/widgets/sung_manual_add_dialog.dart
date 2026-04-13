import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_dialog_shell.dart';
import '../../../../core/widgets/app_labeled_text_field.dart';
import '../../../../domain/enums/sung_source_type.dart';
import '../../domain/sing_result_form_validator.dart';
import '../providers/sung_list_controller.dart';

class SungManualAddDialog extends ConsumerStatefulWidget {
  const SungManualAddDialog({
    super.key,
    this.dialogTitle = '採点結果を追加',
    this.submitLabel = '追加',
    this.initialTitle = '',
    this.initialArtist = '',
    this.initialScoreText = '',
    this.initialSungAt,
    this.sourceType = SungSourceType.manual,
    this.imagePath,
    this.rawOcrText,
  });

  final String dialogTitle;
  final String submitLabel;
  final String initialTitle;
  final String initialArtist;
  final String initialScoreText;
  final DateTime? initialSungAt;
  final SungSourceType sourceType;
  final String? imagePath;
  final String? rawOcrText;

  @override
  ConsumerState<SungManualAddDialog> createState() =>
      _SungManualAddDialogState();
}

class _SungManualAddDialogState extends ConsumerState<SungManualAddDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _artistController;
  late final TextEditingController _scoreController;
  String? _titleError;
  String? _scoreError;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _artistController = TextEditingController(text: widget.initialArtist);
    _scoreController = TextEditingController(text: widget.initialScoreText);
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
    return AppDialogShell(
      title: widget.dialogTitle,
      onClose: () => Navigator.of(context).pop(false),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (widget.imagePath != null || widget.rawOcrText != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                '画像読み込み結果を引き継いで入力できます。',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ),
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
          AppLabeledTextField(
            label: '得点',
            controller: _scoreController,
            hintText: '得点',
            errorText: _scoreError,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          FilledButton(onPressed: _submit, child: Text(widget.submitLabel)),
        ],
      ),
    );
  }

  void _submit() {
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
          sungAt: widget.initialSungAt,
          sourceType: widget.sourceType,
          imagePath: widget.imagePath,
          rawOcrText: widget.rawOcrText,
        );
    ref.read(sungListControllerProvider.notifier).showSheet();
    Navigator.of(context).pop(true);
  }
}
