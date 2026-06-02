import '../../core/design/theme/app_palette.dart';

/// 由當日統計即時推導吉祥物心情（不存 DB）。規則簡單、可調。
MascotMood computeMood({
  required int completed,
  required int created,
  required int overdue,
}) {
  if (overdue >= 3) return MascotMood.anxious;
  if (overdue >= 1) return MascotMood.nudge;
  // 沒逾期：看今天有沒有在推進
  if (created == 0) return MascotMood.calm;
  final ratio = completed / created;
  return ratio >= 0.6 ? MascotMood.happy : MascotMood.calm;
}

/// 吉祥物對應的招呼語（繁中台灣口吻，帶點個性）。
String mascotGreeting(MascotMood mood) => switch (mood) {
      MascotMood.happy => '今天清得很漂亮，繼續保持！',
      MascotMood.calm => '節奏剛剛好，想記點什麼嗎？',
      MascotMood.nudge => '有件事快到期囉，要不要看一下？',
      MascotMood.anxious => '積了幾件事，我們一件一件來 👀',
    };
