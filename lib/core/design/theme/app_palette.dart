import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

/// 吉祥物心情（由 DailyStats 即時算出，不存 DB）。
/// 每種心情對應一組語意色,用來驅動 widget / 首頁吉祥物。
enum MascotMood { happy, calm, nudge, anxious }

/// 語意色彩層（Semantic tokens）。
///
/// 組件**只**透過這層取色（`context.palette.xxx`），primitive 的 [AppColors]
/// 不直接出現在組件裡。換主題 / 做深色 / 微調品牌色只改這一個檔。
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bg,
    required this.bgSubtle,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.actionFill,
    required this.actionFillPressed,
    required this.onAction,
    required this.accent,
    required this.accentSoft,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
    required this.moodHappy,
    required this.moodCalm,
    required this.moodNudge,
    required this.moodAnxious,
  });

  // 背景 / 表面
  final Color bg; // 主背景（奶油）
  final Color bgSubtle; // 次要背景（粉奶油）
  final Color surface; // 卡片
  final Color surfaceElevated; // 浮層 / 面板
  final Color border; // 邊框
  final Color divider; // 分隔線

  // 文字
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  // 主要動作（鼠尾草綠按鈕，深色文字）
  final Color actionFill;
  final Color actionFillPressed;
  final Color onAction; // 按鈕上的文字

  // 強調（珊瑚）
  final Color accent;
  final Color accentSoft;

  // 機能
  final Color success;
  final Color warning;
  final Color danger;
  final Color onDanger;

  // 吉祥物心情
  final Color moodHappy;
  final Color moodCalm;
  final Color moodNudge;
  final Color moodAnxious;

  Color mood(MascotMood m) => switch (m) {
        MascotMood.happy => moodHappy,
        MascotMood.calm => moodCalm,
        MascotMood.nudge => moodNudge,
        MascotMood.anxious => moodAnxious,
      };

  /// 亮色（主要）—— 對應參考設計。
  static const light = AppPalette(
    bg: AppColors.cream100,
    bgSubtle: AppColors.cream200,
    surface: AppColors.cream50,
    surfaceElevated: Color(0xFFFFFFFF),
    border: AppColors.cream400,
    divider: AppColors.cream300,
    textPrimary: AppColors.ink900,
    textSecondary: AppColors.ink500,
    textMuted: AppColors.ink300,
    actionFill: AppColors.sage500,
    actionFillPressed: AppColors.sage600,
    onAction: AppColors.ink900,
    accent: AppColors.coral500,
    accentSoft: AppColors.coral300,
    success: AppColors.success,
    warning: AppColors.warning,
    danger: AppColors.danger,
    onDanger: Color(0xFFFFFFFF),
    moodHappy: AppColors.sage500,
    moodCalm: AppColors.teal400,
    moodNudge: AppColors.warning,
    moodAnxious: AppColors.coral500,
  );

  @override
  AppPalette copyWith({
    Color? bg,
    Color? bgSubtle,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? actionFill,
    Color? actionFillPressed,
    Color? onAction,
    Color? accent,
    Color? accentSoft,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onDanger,
    Color? moodHappy,
    Color? moodCalm,
    Color? moodNudge,
    Color? moodAnxious,
  }) {
    return AppPalette(
      bg: bg ?? this.bg,
      bgSubtle: bgSubtle ?? this.bgSubtle,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      actionFill: actionFill ?? this.actionFill,
      actionFillPressed: actionFillPressed ?? this.actionFillPressed,
      onAction: onAction ?? this.onAction,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      moodHappy: moodHappy ?? this.moodHappy,
      moodCalm: moodCalm ?? this.moodCalm,
      moodNudge: moodNudge ?? this.moodNudge,
      moodAnxious: moodAnxious ?? this.moodAnxious,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      bg: Color.lerp(bg, other.bg, t)!,
      bgSubtle: Color.lerp(bgSubtle, other.bgSubtle, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      actionFill: Color.lerp(actionFill, other.actionFill, t)!,
      actionFillPressed:
          Color.lerp(actionFillPressed, other.actionFillPressed, t)!,
      onAction: Color.lerp(onAction, other.onAction, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      moodHappy: Color.lerp(moodHappy, other.moodHappy, t)!,
      moodCalm: Color.lerp(moodCalm, other.moodCalm, t)!,
      moodNudge: Color.lerp(moodNudge, other.moodNudge, t)!,
      moodAnxious: Color.lerp(moodAnxious, other.moodAnxious, t)!,
    );
  }
}
