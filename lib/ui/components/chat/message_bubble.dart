import 'package:flutter/material.dart';

import '../../../core/design/theme/app_palette.dart';
import '../../../core/design/theme/app_theme.dart';
import '../../../core/design/tokens/app_radii.dart';
import '../../../core/design/tokens/app_spacing.dart';
import '../../../features/chat/chat_message.dart';
import '../mascot_badge.dart';
import 'command_card.dart';

/// 一則聊天訊息。依 role 決定左右與配色,依 kind 決定內容。
class MessageBubble extends StatelessWidget {
  const MessageBubble({required this.message, super.key});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.isSystem) return _SystemLine(text: message.text ?? '');

    // 指令卡片:寬版 + Beeko 頭像(不套一般氣泡外框)
    if (message.kind == MessageKind.commandCard) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const MascotBadge(mood: MascotMood.calm, size: 30),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: CommandCard(commandKey: message.text ?? '')),
          ],
        ),
      );
    }

    final p = context.palette;
    final isUser = message.isUser;

    final bubble = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.74,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: isUser ? p.actionFill : p.surface,
        borderRadius: _bubbleRadius(isUser),
        border: isUser ? null : Border.all(color: p.border),
      ),
      child: _content(context, isUser),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            const MascotBadge(mood: MascotMood.calm, size: 30),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(child: bubble),
        ],
      ),
    );
  }

  BorderRadius _bubbleRadius(bool isUser) {
    const r = Radius.circular(AppRadii.lg);
    const tight = Radius.circular(AppRadii.sm);
    return BorderRadius.only(
      topLeft: r,
      topRight: r,
      bottomLeft: isUser ? r : tight,
      bottomRight: isUser ? tight : r,
    );
  }

  Widget _content(BuildContext context, bool isUser) {
    final p = context.palette;
    final textColor = isUser ? p.onAction : p.textPrimary;

    final textWidget = Text(
      message.text ?? '',
      style: context.text.bodyLarge?.copyWith(color: textColor),
    );

    switch (message.kind) {
      case MessageKind.voice:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  message.status == MessageStatus.sending
                      ? Icons.graphic_eq
                      : Icons.mic,
                  size: 16,
                  color: textColor.withValues(alpha: 0.8),
                ),
                const SizedBox(width: 6),
                Flexible(child: textWidget),
              ],
            ),
            if (message.status == MessageStatus.sending)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '辨識中…',
                  style: context.text.bodySmall
                      ?.copyWith(color: textColor.withValues(alpha: 0.7)),
                ),
              ),
          ],
        );

      case MessageKind.taskCard:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if ((message.text ?? '').isNotEmpty) ...[
              textWidget,
              const SizedBox(height: AppSpacing.xs),
            ],
            if (message.task != null) _TaskCardInline(task: message.task!),
          ],
        );

      case MessageKind.commandCard:
        return const SizedBox.shrink(); // 已在 build 提前處理
      case MessageKind.aiProposal:
      case MessageKind.command:
      case MessageKind.text:
        return textWidget;
    }
  }
}

/// 內嵌在 Beeko 氣泡裡的 task 卡片。
class _TaskCardInline extends StatelessWidget {
  const _TaskCardInline({required this.task});
  final TaskCardData task;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: p.bgSubtle,
        borderRadius: AppRadii.brMd,
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          Icon(
            task.done ? Icons.check_circle : Icons.radio_button_unchecked,
            color: task.done ? p.success : p.textMuted,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title, style: context.text.titleSmall),
                if (task.dueLabel != null)
                  Text('🔔 ${task.dueLabel}', style: context.text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SystemLine extends StatelessWidget {
  const _SystemLine({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Center(
        child: Text(text, style: context.text.labelSmall),
      ),
    );
  }
}
