import 'package:flutter/material.dart';

import '../../core/design/theme/app_theme.dart';
import '../../core/design/tokens/app_durations.dart';
import '../../core/design/tokens/app_radii.dart';
import '../../core/design/tokens/app_shadows.dart';

enum AppButtonVariant {
  /// 鼠尾草綠填色藥丸（主要動作）
  primary,

  /// 奶油底 + 邊框（次要）
  secondary,

  /// 純文字
  ghost,

  /// 危險（刪除帳號之類）
  danger,
}

enum AppButtonSize { regular, large }

/// 全圓角藥丸按鈕，含按壓縮放回饋。所有顏色取自語意 token。
class AppButton extends StatefulWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.icon,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool expand;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final disabled = widget.onPressed == null;

    final (bg, fg, border, shadow) = switch (widget.variant) {
      AppButtonVariant.primary => (
          _pressed ? p.actionFillPressed : p.actionFill,
          p.onAction,
          null,
          AppShadows.button,
        ),
      AppButtonVariant.secondary => (
          _pressed ? p.bgSubtle : p.surface,
          p.textPrimary,
          p.border,
          <BoxShadow>[],
        ),
      AppButtonVariant.ghost => (
          _pressed ? p.bgSubtle : Colors.transparent,
          p.textPrimary,
          null,
          <BoxShadow>[],
        ),
      AppButtonVariant.danger => (
          _pressed ? p.danger.withValues(alpha: 0.85) : p.danger,
          p.onDanger,
          null,
          <BoxShadow>[],
        ),
    };

    final vPad = widget.size == AppButtonSize.large ? 16.0 : 13.0;

    return Opacity(
      opacity: disabled ? 0.45 : 1,
      child: GestureDetector(
        onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: disabled ? null : () => setState(() => _pressed = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: AppDurations.fast,
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: AppDurations.fast,
            width: widget.expand ? double.infinity : null,
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: vPad),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: AppRadii.brPill,
              border: border == null ? null : Border.all(color: border),
              boxShadow: disabled ? const [] : shadow,
            ),
            child: Row(
              mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 18, color: fg),
                  const SizedBox(width: 8),
                ],
                Text(
                  widget.label,
                  style: context.text.labelLarge?.copyWith(color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
