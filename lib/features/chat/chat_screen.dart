import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/theme/app_theme.dart';
import '../../core/design/tokens/app_spacing.dart';
import '../../ui/components/chat/beeko_header.dart';
import '../../ui/components/chat/composer.dart';
import '../../ui/components/chat/message_bubble.dart';
import '../capture/capture_providers.dart';
import '../capture/capture_state.dart';
import 'chat_controller.dart';

/// 主畫面:與 Beeko 的聊天室。
/// 頂部常駐 Beeko(選單)+ 訊息流(DB)+ 模型下載提示 + 底部輸入列。
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(messagesProvider).valueOrNull ?? const [];
    final mood = ref.watch(mascotMoodProvider);
    final ctrl = ref.read(chatControllerProvider);
    final machine = ref.read(captureMachineProvider);

    // 新訊息就捲到底
    ref.listen(messagesProvider, (_, __) => _toBottom());

    // 捕捉狀態機快照 → 寫成訊息
    ref.listen(captureSnapshotProvider, (_, next) {
      final s = next.value;
      if (s != null) ctrl.onCapture(s);
    });

    final isRecording =
        ref.watch(captureSnapshotProvider).valueOrNull?.status ==
            CaptureStatus.recording;

    // 模型下載進度(0~1);就緒前麥克風禁用 + 顯示進度條
    final modelProgress = ref.watch(modelDownloadProvider).valueOrNull ?? 0;
    final modelReady = modelProgress >= 1.0;

    return Scaffold(
      body: Column(
        children: [
          BeekoHeader(mood: mood),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              itemCount: messages.length,
              itemBuilder: (_, i) => MessageBubble(message: messages[i]),
            ),
          ),
          if (!modelReady) _ModelBanner(progress: modelProgress),
          Composer(
            isRecording: isRecording,
            micEnabled: modelReady,
            onSend: ctrl.sendText,
            onVoiceStart: machine.startRecording,
            onVoiceEnd: machine.stopRecording,
          ),
        ],
      ),
    );
  }
}

/// 首次下載辨識模型的提示條(進度)。
class _ModelBanner extends StatelessWidget {
  const _ModelBanner({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final pct = (progress * 100).round();
    return Container(
      width: double.infinity,
      color: p.bgSubtle,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            progress <= 0
                ? '🐝 首次設定:準備下載辨識模型…'
                : '🐝 首次設定:下載辨識模型 $pct%(約 142MB,只需一次)',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress <= 0 ? null : progress,
              minHeight: 4,
              backgroundColor: p.divider,
              valueColor: AlwaysStoppedAnimation(p.actionFill),
            ),
          ),
        ],
      ),
    );
  }
}
