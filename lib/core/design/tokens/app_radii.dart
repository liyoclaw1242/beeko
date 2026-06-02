import 'package:flutter/painting.dart';

/// 圓角尺度。參考設計：卡片大圓角、按鈕/標籤全圓角藥丸。
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16; // 卡片預設
  static const double xl = 20; // 大卡片 / 底部面板
  static const double xxl = 28;
  static const double pill = 999; // 藥丸按鈕、chip

  static const BorderRadius brSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius brMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius brLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius brXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius brPill = BorderRadius.all(Radius.circular(pill));

  /// 底部面板（上緣圓角）
  static const BorderRadius brSheet = BorderRadius.vertical(
    top: Radius.circular(xxl),
  );
}
