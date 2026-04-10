import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/primary_action_button.dart';
import '../providers/sung_list_controller.dart';
import '../widgets/sung_list_sheet.dart';
import '../widgets/sung_manual_add_dialog.dart';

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
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('OCR導線は後続実装です')),
                    );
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
                    await showDialog<void>(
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
}
