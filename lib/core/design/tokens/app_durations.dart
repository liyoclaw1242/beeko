/// 動效時間與曲線。吉祥物的小動作、按壓回饋統一從這裡取。
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 120); // 按壓回饋
  static const Duration base = Duration(milliseconds: 220); // 一般轉場
  static const Duration slow = Duration(milliseconds: 360); // 面板 / 大轉場
  static const Duration mascot = Duration(milliseconds: 600); // 吉祥物表情切換
}
