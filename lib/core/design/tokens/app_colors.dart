import 'package:flutter/painting.dart';

/// 原始色票（Primitive tokens）—— 直接從參考設計（暖奶油 + 鼠尾草綠 +
/// 珊瑚紅/藍綠半色調插圖）取色。**這層只放「值」，不帶語意**。
///
/// 語意對應（背景 / 文字 / 動作…）在 [AppPalette]（ThemeExtension）。
/// 組件永遠透過語意層取色，不直接引用這裡的常數，方便日後換主題 / 做深色。
abstract final class AppColors {
  // ── 暖奶油中性色階（紙感底色）──────────────────
  static const cream50 = Color(0xFFFBF7F0); // 最淺，卡片/浮層
  static const cream100 = Color(0xFFF6EFE4); // 主背景
  static const cream200 = Color(0xFFF1E6DB); // 次要表面 / onboarding 粉奶油
  static const cream300 = Color(0xFFE8DCCB); // 分隔、輸入框底
  static const cream400 = Color(0xFFDDCDB8); // hairline / 邊框（深一點）

  // ── 暖灰墨色（文字）────────────────────────────
  static const ink900 = Color(0xFF221E18); // 主文字（暖近黑）
  static const ink700 = Color(0xFF4A433A);
  static const ink500 = Color(0xFF6E665A); // 次要文字
  static const ink300 = Color(0xFF9C9384); // 提示 / disabled

  // ── 鼠尾草綠（主要動作色）──────────────────────
  static const sage300 = Color(0xFFB6CCC7);
  static const sage400 = Color(0xFF9DBAB4);
  static const sage500 = Color(0xFF8AACA6); // 主按鈕填色
  static const sage600 = Color(0xFF73968F); // 按下 / hover
  static const sage700 = Color(0xFF5C7B75);

  // ── 珊瑚紅（強調 / 插圖半色調 / 警示）───────────
  static const coral300 = Color(0xFFF3C2B3);
  static const coral400 = Color(0xFFECA591);
  static const coral500 = Color(0xFFE58E76); // 強調點綴 / 吉祥物焦慮
  static const coral600 = Color(0xFFD2745A); // 錯誤 / 危險動作

  // ── 藍綠（插圖第二強調）────────────────────────
  static const teal400 = Color(0xFF7FA8A3);
  static const teal500 = Color(0xFF5F8C88);

  // ── 機能色 ─────────────────────────────────────
  static const success = Color(0xFF6BA68A); // 完成勾選綠
  static const warning = Color(0xFFD9A14B); // 逾期黃
  static const danger = coral600;

  // 透明 / 陰影
  static const shadowWarm = Color(0x1A4A433A); // 暖調低透明陰影
  static const overlay = Color(0x66221E18);
}
