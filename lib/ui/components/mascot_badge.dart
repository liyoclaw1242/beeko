import 'package:flutter/material.dart';

import '../../core/design/theme/app_palette.dart';
import '../../core/design/theme/app_theme.dart';
import '../../core/design/tokens/app_durations.dart';

/// 吉祥物頭像。
///
/// 載入 `assets/mascot/<mood>.png`(檔名 = [MascotMood] 列舉名:
/// happy/calm/nudge/anxious),裁成圓形、外加一圈「心情色」光環。
///
/// **圖檔尚未放入時,自動退回程式畫的佔位臉**,app 照常運作 ——
/// 你把圖丟進 `assets/mascot/` 後不需改任何程式碼。
class MascotBadge extends StatelessWidget {
  const MascotBadge({
    required this.mood,
    this.size = 96,
    this.showRing = true,
    super.key,
  });

  final MascotMood mood;
  final double size;

  /// 是否顯示外圈心情光環(小頭像可關)。
  final bool showRing;

  String get _assetPath => 'assets/mascot/${mood.name}.png';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ring = p.mood(mood);
    final ringWidth = size < 40 ? 1.5 : 2.0;

    return AnimatedContainer(
      duration: AppDurations.mascot,
      curve: Curves.easeOutBack,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ring.withValues(alpha: 0.18),
        shape: BoxShape.circle,
        border: showRing ? Border.all(color: ring, width: ringWidth) : null,
      ),
      child: ClipOval(
        child: Padding(
          padding: EdgeInsets.all(size * 0.06),
          child: Image.asset(
            _assetPath,
            fit: BoxFit.cover,
            width: size,
            height: size,
            // 圖還沒放進 assets/mascot/ → 退回佔位臉
            errorBuilder: (_, __, ___) => _FallbackFace(mood: mood, size: size),
          ),
        ),
      ),
    );
  }
}

/// 無圖時的程式畫佔位臉(原本的版本)。
class _FallbackFace extends StatelessWidget {
  const _FallbackFace({required this.mood, required this.size});

  final MascotMood mood;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(_face, style: TextStyle(fontSize: size * 0.34)),
    );
  }

  String get _face => switch (mood) {
        MascotMood.happy => '◕ ◡ ◕',
        MascotMood.calm => '· ◡ ·',
        MascotMood.nudge => '◔ _ ◔',
        MascotMood.anxious => '⊙ ﹏ ⊙',
      };
}
