import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/converters/enums.dart';
import '../../../core/db/database.dart';
import '../../../core/design/theme/app_theme.dart';
import '../../../core/design/tokens/app_radii.dart';
import '../../../core/design/tokens/app_spacing.dart';
import '../../../features/commands/command.dart';
import '../../../features/tasks/task_repo.dart';
import '../app_card.dart';

/// Beeko 對 `/指令` 回的卡片。依 [commandKey] 即時查 DB 渲染。
class CommandCard extends ConsumerWidget {
  const CommandCard({required this.commandKey, super.key});
  final String commandKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cmd = CommandInterpreter.fromKey(commandKey);
    if (cmd == null) {
      return Text('(未知指令)', style: context.text.bodyMedium);
    }
    return switch (cmd) {
      BeekoCommand.today => _TasksCard(
          cmd: cmd,
          filter: (t) => _isToday(t.createdAt),
          empty: '今天還沒有記事,按麥克風跟我說一件吧 🐝',
        ),
      BeekoCommand.tasks => _TasksCard(
          cmd: cmd,
          filter: (t) => t.status == TaskStatus.pending,
          empty: '目前沒有待辦,輕鬆一下 ✨',
        ),
      BeekoCommand.inbox => _TasksCard(
          cmd: cmd,
          filter: (t) => t.needsReview,
          empty: '待整理匣是空的 ✨',
        ),
      BeekoCommand.review => const _ReviewCard(),
      BeekoCommand.reminders => _InfoCard(
          cmd: cmd,
          lines: const ['還沒有提醒。', '設定提醒 + 推播功能即將推出 🔔'],
        ),
      BeekoCommand.settings => _SettingsCard(cmd: cmd),
    };
  }
}

bool _isToday(DateTime d) {
  final now = DateTime.now();
  return d.year == now.year && d.month == now.month && d.day == now.day;
}

/// 卡片外殼:標題列 + 內容。
class _Shell extends StatelessWidget {
  const _Shell({required this.cmd, required this.child});
  final BeekoCommand cmd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(cmd.icon, size: 18, color: p.accent),
              const SizedBox(width: AppSpacing.xs),
              Text(cmd.label, style: context.text.titleMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class _TasksCard extends ConsumerWidget {
  const _TasksCard({
    required this.cmd,
    required this.filter,
    required this.empty,
  });
  final BeekoCommand cmd;
  final bool Function(Task) filter;
  final String empty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(allTasksProvider).valueOrNull ?? const [];
    final tasks = all.where(filter).toList();
    return _Shell(
      cmd: cmd,
      child: tasks.isEmpty
          ? Text(empty, style: context.text.bodyMedium)
          : Column(
              children: [
                for (final t in tasks) _TaskRow(task: t),
              ],
            ),
    );
  }
}

class _TaskRow extends ConsumerWidget {
  const _TaskRow({required this.task});
  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final done = task.status == TaskStatus.done;
    return InkWell(
      borderRadius: AppRadii.brSm,
      onTap: () => ref.read(taskRepoProvider).toggle(task.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Icon(
              done ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 20,
              color: done ? p.success : p.textMuted,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                task.title,
                style: context.text.bodyLarge?.copyWith(
                  decoration: done ? TextDecoration.lineThrough : null,
                  color: done ? p.textMuted : p.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends ConsumerWidget {
  const _ReviewCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(allTasksProvider).valueOrNull ?? const [];
    final todayCreated = all.where((t) => _isToday(t.createdAt)).length;
    final todayDone = all
        .where(
          (t) =>
              t.status == TaskStatus.done &&
              t.completedAt != null &&
              _isToday(t.completedAt!),
        )
        .length;
    final pending = all.where((t) => t.status == TaskStatus.pending).length;

    return _Shell(
      cmd: BeekoCommand.review,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _Stat(value: '$todayCreated', label: '今天記下'),
          _Stat(value: '$todayDone', label: '今天完成'),
          _Stat(value: '$pending', label: '待辦中'),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: context.text.displayMedium),
        const SizedBox(height: 2),
        Text(label, style: context.text.bodySmall),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.cmd, required this.lines});
  final BeekoCommand cmd;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return _Shell(
      cmd: cmd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(l, style: context.text.bodyMedium),
            ),
        ],
      ),
    );
  }
}

class _SettingsCard extends ConsumerWidget {
  const _SettingsCard({required this.cmd});
  final BeekoCommand cmd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(allTasksProvider).valueOrNull ?? const [];
    return _Shell(
      cmd: cmd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🔒 你的資料只存在這支手機(加密)', style: context.text.bodyMedium),
          const SizedBox(height: AppSpacing.xs),
          Text('・待辦 ${all.length} 件', style: context.text.bodyMedium),
          Text('・辨識模型:base(本地)', style: context.text.bodyMedium),
          Text('・更多設定即將推出 ⚙️', style: context.text.bodySmall),
        ],
      ),
    );
  }
}
