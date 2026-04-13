import 'package:flutter/material.dart';

import '../../../../domain/enums/sung_source_type.dart';

class SungImportSourceSheet extends StatelessWidget {
  const SungImportSourceSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              '採点結果を読み込む',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).pop(SungSourceType.camera);
              },
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('採点結果を撮影する'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop(SungSourceType.gallery);
              },
              icon: const Icon(Icons.folder_open_outlined),
              label: const Text('フォルダから選択する'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('キャンセル'),
            ),
          ],
        ),
      ),
    );
  }
}
