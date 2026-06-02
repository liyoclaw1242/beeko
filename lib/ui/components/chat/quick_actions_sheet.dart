import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/theme/app_theme.dart';
import '../../../core/design/tokens/app_radii.dart';
import '../../../core/design/tokens/app_spacing.dart';
import '../../../features/chat/chat_controller.dart';
import '../../../features/commands/command.dart';

/// 點 Beeko 後彈出的「常用功能」面板。
/// 每個項目 = 對 Beeko 下 `/指令`,聊天室會回一張卡片。
class QuickActionsSheet extends ConsumerWidget {
  const QuickActionsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const QuickActionsSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: p.surfaceElevated,
        borderRadius: AppRadii.brSheet,
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: p.divider,
                borderRadius: AppRadii.brPill,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('常用功能', style: context.text.headlineSmall),
            ),
            const SizedBox(height: AppSpacing.md),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 1.05,
              children: [
                for (final cmd in BeekoCommand.values)
                  _ActionTile(
                    cmd: cmd,
                    onTap: () {
                      Navigator.of(context).pop();
                      ref.read(chatControllerProvider).runCommand(cmd);
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.cmd, required this.onTap});
  final BeekoCommand cmd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.surface,
      borderRadius: AppRadii.brLg,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.brLg,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppRadii.brLg,
            border: Border.all(color: p.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(cmd.icon, color: p.textPrimary, size: 26),
              const SizedBox(height: AppSpacing.xs),
              Text(cmd.label, style: context.text.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}
