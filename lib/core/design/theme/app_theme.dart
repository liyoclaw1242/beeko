import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_typography.dart';
import 'app_palette.dart';

/// 把所有 token 組裝成 [ThemeData]。`main` 只引用 [AppTheme.light]。
abstract final class AppTheme {
  static ThemeData get light {
    const p = AppPalette.light;

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.sage500,
      brightness: Brightness.light,
    ).copyWith(
      surface: p.bg,
      primary: p.actionFill,
      onPrimary: p.onAction,
      secondary: p.accent,
      error: p.danger,
      onError: p.onDanger,
      outline: p.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bg,
      textTheme: AppTypography.textTheme,
      splashFactory: InkSparkle.splashFactory,

      // 語意 token 掛上 ThemeExtension —— 組件用 context.palette 取
      extensions: const [p],

      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.textTheme.headlineSmall,
        foregroundColor: p.textPrimary,
      ),

      dividerTheme: DividerThemeData(
        color: p.divider,
        thickness: 1,
        space: 1,
      ),

      // 預設按鈕外觀也對齊設計（雖然多數情況用自製 AppButton）
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.actionFill,
          foregroundColor: p.onAction,
          textStyle: AppTypography.textTheme.labelLarge,
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.brPill),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          elevation: 0,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle:
            AppTypography.textTheme.bodyMedium?.copyWith(color: p.textMuted),
        border: OutlineInputBorder(
          borderRadius: AppRadii.brMd,
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.brMd,
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.brMd,
          borderSide: BorderSide(color: p.actionFill, width: 1.5),
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.brSheet),
      ),
    );
  }
}

/// 組件取用語意 token / 文字的人因糖：`context.palette`、`context.text`。
extension AppThemeX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
