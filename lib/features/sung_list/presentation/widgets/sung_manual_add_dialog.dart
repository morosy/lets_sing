import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_dialog_shell.dart';
import '../../../../core/widgets/app_labeled_text_field.dart';
import '../../domain/sing_result_form_validator.dart';
import '../providers/sung_list_controller.dart';

class SungManualAddDialog extends ConsumerStatefulWidget {
  const SungManualAddDialog({super.key});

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
    _titleController = TextEditingController();
    _artistController = TextEditingController();
    _scoreController = TextEditingController();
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
      title: '採点結果を追加',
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
          AppLabeledTextField(
            label: '得点',
            controller: _scoreController,
            hintText: '得点',
            errorText: _scoreError,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          FilledButton(onPressed: _submit, child: const Text('追加')),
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
        );
    ref.read(sungListControllerProvider.notifier).showSheet();
    Navigator.of(context).pop();
  }
}
