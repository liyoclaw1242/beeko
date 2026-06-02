import 'package:flutter/material.dart';

import '../../core/design/theme/app_theme.dart';
import '../../core/design/tokens/app_radii.dart';

/// 藥丸標籤 / 可選 chip —— 參考設計的「+ Society」「Slang」分類選擇。
class AppChip extends StatelessWidget {
  const AppChip({
    required this.label,
    this.selected = false,
    this.onTap,
    this.leadingIcon,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.brPill,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? p.actionFill : p.surface,
            borderRadius: AppRadii.brPill,
            border: Border.all(
              color: selected ? p.actionFill : p.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                leadingIcon ?? (selected ? Icons.check : Icons.add),
                size: 15,
                color: selected ? p.onAction : p.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.text.labelMedium?.copyWith(
                  color: selected ? p.onAction : p.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
