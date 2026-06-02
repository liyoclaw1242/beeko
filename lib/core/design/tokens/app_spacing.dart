/// 間距尺度（4pt 基準）。所有 padding / gap 都從這裡取，避免魔術數字。
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16; // 預設內距
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 48;

  /// 畫面左右安全內距（參考設計卡片留白偏大）
  static const double screenH = 20;
}
