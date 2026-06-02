import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// 字體系統。參考設計：**編輯感襯線標題（Fraunces）+ UI sans 內文（Inter）**。
///
/// 之後若要完全離線，把字檔放進 assets/fonts、改用 `TextStyle(fontFamily: ...)`，
/// 並移除 google_fonts 依賴即可（pubspec 已備好註解）。
abstract final class AppTypography {
  /// 標題襯線（顯示/標題用）
  static TextStyle _serif({
    required double size,
    double height = 1.2,
    FontWeight weight = FontWeight.w600,
    double letterSpacing = -0.2,
    Color color = AppColors.ink900,
  }) =>
      GoogleFonts.fraunces(
        fontSize: size,
        height: height,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        color: color,
      );

  /// UI sans（內文/按鈕/標籤）
  static TextStyle _sans({
    required double size,
    double height = 1.4,
    FontWeight weight = FontWeight.w400,
    double letterSpacing = 0,
    Color color = AppColors.ink900,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        height: height,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        color: color,
      );

  /// 對應 Material [TextTheme]，組件透過 `Theme.of(context).textTheme` 取用。
  static TextTheme get textTheme => TextTheme(
        // 大標 —— 例如吉祥物問候、單字大標
        displayLarge: _serif(size: 34, height: 1.15, weight: FontWeight.w600),
        displayMedium: _serif(size: 28, height: 1.18),
        // 區塊標題 —— 「今天」「待整理」
        headlineMedium: _serif(size: 24, height: 1.2),
        headlineSmall: _serif(size: 20, height: 1.25),
        titleLarge: _serif(size: 18, weight: FontWeight.w600, height: 1.3),
        // 卡片標題 / 列表項（用 sans 較好閱讀小字）
        titleMedium: _sans(size: 16, weight: FontWeight.w600, height: 1.3),
        titleSmall: _sans(size: 14, weight: FontWeight.w600, height: 1.3),
        // 內文
        bodyLarge: _sans(size: 16, height: 1.5, color: AppColors.ink700),
        bodyMedium: _sans(size: 14, height: 1.5, color: AppColors.ink700),
        bodySmall: _sans(size: 13, height: 1.45, color: AppColors.ink500),
        // 按鈕 / 標籤
        labelLarge:
            _sans(size: 15, weight: FontWeight.w600, letterSpacing: 0.1),
        labelMedium: _sans(size: 13, weight: FontWeight.w600),
        labelSmall: _sans(
          size: 11,
          weight: FontWeight.w600,
          letterSpacing: 0.4,
          color: AppColors.ink500,
        ),
      );
}
