import 'package:flutter/material.dart';

import '../../../core/design/theme/app_palette.dart';
import '../../../core/design/theme/app_theme.dart';
import '../../../core/design/tokens/app_spacing.dart';
import '../mascot_badge.dart';
import 'quick_actions_sheet.dart';

/// 頂部常駐大 Beeko —— 同時是「招呼」與「選單列」。
/// 點它 → 開常用功能面板(像一般 App 的 menu)。
class BeekoHeader extends StatelessWidget {
  const BeekoHeader({required this.mood, super.key});

  final MascotMood mood;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.bg,
      child: InkWell(
        onTap: () => QuickActionsSheet.show(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                MascotBadge(mood: mood, size: 44),
                const SizedBox(width: AppSpacing.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Beeko', style: context.text.titleLarge),
                    Text('點點我打開常用功能', style: context.text.bodySmall),
                  ],
                ),
                const Spacer(),
                Icon(Icons.grid_view_rounded, color: p.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
