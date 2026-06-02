import 'package:flutter/material.dart';

import '../../core/design/theme/app_theme.dart';
import '../../core/design/tokens/app_spacing.dart';
import '../../ui/components/app_button.dart';
import '../../ui/components/app_card.dart';
import '../../ui/components/app_chip.dart';
import '../../ui/components/mascot_badge.dart';
import 'mascot_mood.dart';

/// 示範首頁 —— 展示 design system 套用後的樣貌。
/// 之後會接上真實資料（DailyStats → 心情、Captures → inbox 列表）。
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    // TODO: 之後改為從 DailyStats 讀。先用假資料展示心情。
    const completed = 2, created = 5, overdue = 1;
    final mood = computeMood(
      completed: completed,
      created: created,
      overdue: overdue,
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenH,
            vertical: AppSpacing.lg,
          ),
          children: [
            // ── 吉祥物問候區 ──────────────────────
            Center(
              child: Column(
                children: [
                  MascotBadge(mood: mood),
                  const SizedBox(height: AppSpacing.md),
                  Text('哈囉，今天好嗎', style: context.text.displayMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    mascotGreeting(mood),
                    style: context.text.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // ── 今日進度卡 ────────────────────────
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('今天的進度', style: context.text.titleMedium),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          '完成 $completed / $created · 逾期 $overdue',
                          style: context.text.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const _ProgressRing(value: completed / created),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── 待整理 inbox（示意）───────────────
            Text('待整理', style: context.text.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              onTap: () {},
              child: Row(
                children: [
                  Icon(Icons.graphic_eq, color: p.accent),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('明天下午三點打給房東', style: context.text.titleSmall),
                        const SizedBox(height: 2),
                        Text('語音 · 待確認', style: context.text.bodySmall),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: p.textMuted),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── 分類 chips（示意）─────────────────
            const Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppChip(label: '工作', selected: true),
                AppChip(label: '生活'),
                AppChip(label: '健康'),
                AppChip(label: '採買'),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),

            // ── 主要動作：錄音捕捉 ────────────────
            AppButton(
              label: '按住說話，記下待辦',
              icon: Icons.mic,
              size: AppButtonSize.large,
              expand: true,
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: '手動新增',
              variant: AppButtonVariant.secondary,
              expand: true,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: value.clamp(0, 1),
            strokeWidth: 5,
            backgroundColor: p.divider,
            valueColor: AlwaysStoppedAnimation(p.actionFill),
          ),
          Text('${(value * 100).round()}%', style: context.text.labelSmall),
        ],
      ),
    );
  }
}
