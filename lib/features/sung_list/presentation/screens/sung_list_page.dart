import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/primary_action_button.dart';
import '../../../../domain/enums/sung_source_type.dart';
import '../../../../domain/models/imported_score_draft_model.dart';
import '../../../../domain/models/selected_score_image_model.dart';
import '../providers/sung_import_providers.dart';
import '../providers/sung_list_controller.dart';
import '../widgets/sung_import_source_sheet.dart';
import '../widgets/sung_list_sheet.dart';
import '../widgets/sung_manual_add_dialog.dart';
import 'sung_import_camera_page.dart';
import 'sung_import_review_page.dart';

class SungListPage extends ConsumerWidget {
  const SungListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isSheetVisible = ref.watch(
      sungListControllerProvider.select((state) => state.isSheetVisible),
    );

    return SafeArea(
      child: Stack(
        children: <Widget>[
          AnimatedPadding(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.fromLTRB(24, isSheetVisible ? 22 : 96, 24, 120),
            child: Column(
              children: <Widget>[
                Text(
                  '歌ったリスト',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 32),
                PrimaryActionButton(
                  label: '採点結果を読み込む',
                  onPressed: () async {
                    await _openImportFlow(context, ref);
                  },
                  icon: Icons.camera_alt_outlined,
                  height: 180,
                  axis: Axis.vertical,
                  iconSize: 54,
                  spacing: 14,
                ),
                const SizedBox(height: 18),
                PrimaryActionButton(
                  label: '手動で追加',
                  onPressed: () async {
                    await showDialog<bool>(
                      context: context,
                      builder: (BuildContext context) {
                        return const SungManualAddDialog();
                      },
                    );
                  },
                  icon: Icons.edit_outlined,
                  isFilled: false,
                ),
                const Spacer(),
                PrimaryActionButton(
                  label: '歌ったリストを表示',
                  onPressed: () {
                    ref.read(sungListControllerProvider.notifier).showSheet();
                  },
                  icon: Icons.view_list_rounded,
                ),
                const SizedBox(height: 72),
              ],
            ),
          ),
          SungListSheet(isVisible: isSheetVisible),
        ],
      ),
    );
  }

  Future<void> _openImportFlow(BuildContext context, WidgetRef ref) async {
    final SungSourceType? sourceType =
        await showModalBottomSheet<SungSourceType>(
          context: context,
          showDragHandle: true,
          builder: (BuildContext context) {
            return const SungImportSourceSheet();
          },
        );
    if (sourceType == null || !context.mounted) {
      return;
    }

    SelectedScoreImageModel? selectedImage;
    if (sourceType == SungSourceType.camera) {
      selectedImage = await Navigator.of(context).push<SelectedScoreImageModel>(
        MaterialPageRoute<SelectedScoreImageModel>(
          builder: (BuildContext context) {
            return const SungImportCameraPage();
          },
        ),
      );
    } else {
      selectedImage = await ref
          .read(galleryImagePickerServiceProvider)
          .pickImage();
    }

    if (selectedImage == null || !context.mounted) {
      return;
    }

    ImportedScoreDraftModel draft;
    try {
      draft = await ref
          .read(sungImportFlowServiceProvider)
          .buildDraft(selection: selectedImage);
    } catch (_) {
      draft = ImportedScoreDraftModel(
        imagePath: selectedImage.imagePath,
        sourceType: selectedImage.sourceType,
        capturedAt: selectedImage.capturedAt,
      );
    }

    if (!context.mounted) {
      return;
    }

    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) {
          return SungImportReviewPage(draft: draft);
        },
      ),
    );

    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('採点結果を保存しました。')));
    }
  }
}
