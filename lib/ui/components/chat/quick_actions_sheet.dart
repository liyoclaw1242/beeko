import 'package:flutter/material.dart';

import '../../../core/design/theme/app_theme.dart';
import '../../../core/design/tokens/app_radii.dart';
import '../../../core/design/tokens/app_spacing.dart';

/// 點 Beeko 後彈出的「常用功能」面板(等同一般 App 的 menu)。
/// 之後每個項目接到對應頁面 / 指令。
class QuickActionsSheet extends StatelessWidget {
  const QuickActionsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const QuickActionsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const actions = <(IconData, String)>[
      (Icons.today_outlined, '今天'),
      (Icons.checklist_rtl, '所有待辦'),
      (Icons.inbox_outlined, '待整理'),
      (Icons.insights_outlined, '回顧'),
      (Icons.notifications_outlined, '提醒'),
      (Icons.settings_outlined, '設定'),
    ];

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
                for (final (icon, label) in actions)
                  _ActionTile(
                    icon: icon,
                    label: label,
                    onTap: () {
                      Navigator.of(context).pop();
                      // TODO: 接到對應頁面/指令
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
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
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
              Icon(icon, color: p.textPrimary, size: 26),
              const SizedBox(height: AppSpacing.xs),
              Text(label, style: context.text.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}
