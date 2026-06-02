import 'package:flutter/material.dart';

import '../../core/design/theme/app_theme.dart';
import '../../core/design/tokens/app_radii.dart';
import '../../core/design/tokens/app_shadows.dart';
import '../../core/design/tokens/app_spacing.dart';

/// 大圓角、暖底、柔和浮起的卡片 —— 參考設計的基本容器。
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.elevated = false,
    this.bordered = false,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool elevated;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: elevated ? p.surfaceElevated : p.surface,
        borderRadius: AppRadii.brLg,
        border: bordered ? Border.all(color: p.border) : null,
        boxShadow: elevated ? AppShadows.elevated : AppShadows.card,
      ),
      child: child,
    );

    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      borderRadius: AppRadii.brLg,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.brLg,
        child: card,
      ),
    );
  }
}
