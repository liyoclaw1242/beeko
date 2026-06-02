import 'package:flutter/painting.dart';
import 'app_colors.dart';

/// 陰影 —— 暖調、低透明、柔和。參考設計的卡片是「淺浮起」而非銳利投影。
abstract final class AppShadows {
  /// 卡片預設浮起
  static const List<BoxShadow> card = [
    BoxShadow(
      color: AppColors.shadowWarm,
      blurRadius: 16,
      offset: Offset(0, 6),
      spreadRadius: -4,
    ),
  ];

  /// 浮層 / 底部面板（更明顯）
  static const List<BoxShadow> elevated = [
    BoxShadow(
      color: AppColors.shadowWarm,
      blurRadius: 28,
      offset: Offset(0, 12),
      spreadRadius: -6,
    ),
  ];

  /// 藥丸按鈕的輕微浮起
  static const List<BoxShadow> button = [
    BoxShadow(
      color: AppColors.shadowWarm,
      blurRadius: 10,
      offset: Offset(0, 4),
      spreadRadius: -3,
    ),
  ];
}
