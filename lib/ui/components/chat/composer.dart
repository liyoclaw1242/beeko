import 'package:flutter/material.dart';

import '../../../core/design/theme/app_theme.dart';
import '../../../core/design/tokens/app_durations.dart';
import '../../../core/design/tokens/app_radii.dart';
import '../../../core/design/tokens/app_spacing.dart';

/// 底部輸入列:文字輸入 + 麥克風(按住說話)/ 送出。
/// 有文字時右鈕變「送出」,空白時是「麥克風」。
class Composer extends StatefulWidget {
  const Composer({
    required this.onSend,
    required this.onVoiceStart,
    required this.onVoiceEnd,
    this.isRecording = false,
    this.micEnabled = true,
    super.key,
  });

  final ValueChanged<String> onSend;
  final VoidCallback onVoiceStart; // 開始錄音
  final VoidCallback onVoiceEnd; // 結束錄音
  final bool isRecording; // 由 capture snapshot 驅動
  final bool micEnabled; // 模型就緒前禁用麥克風

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final _ctrl = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      final has = _ctrl.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send() {
    widget.onSend(_ctrl.text);
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(top: BorderSide(color: p.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: AppRadii.brXl,
                  border: Border.all(color: p.border),
                ),
                child: TextField(
                  controller: _ctrl,
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.newline,
                  style: context.text.bodyLarge,
                  decoration: InputDecoration(
                    hintText: '跟 Beeko 說點什麼…',
                    hintStyle:
                        context.text.bodyLarge?.copyWith(color: p.textMuted),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            _RightButton(
              hasText: _hasText,
              isRecording: widget.isRecording,
              micEnabled: widget.micEnabled,
              onSend: _send,
              onVoiceStart: widget.onVoiceStart,
              onVoiceEnd: widget.onVoiceEnd,
            ),
          ],
        ),
      ),
    );
  }
}

/// 右側按鈕,三態:
/// - 有文字 → 送出(箭頭),tap 送出
/// - 錄音中 → 停止(stop,珊瑚色),tap 結束錄音
/// - 其餘 → 麥克風,**tap 開始錄音**(改為點一下開始/再點結束,比按住直覺)
class _RightButton extends StatelessWidget {
  const _RightButton({
    required this.hasText,
    required this.isRecording,
    required this.micEnabled,
    required this.onSend,
    required this.onVoiceStart,
    required this.onVoiceEnd,
  });

  final bool hasText;
  final bool isRecording;
  final bool micEnabled;
  final VoidCallback onSend;
  final VoidCallback onVoiceStart;
  final VoidCallback onVoiceEnd;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    // 麥克風模式且模型未就緒 → 禁用(送出鍵不受影響)
    final micDisabled = !hasText && !isRecording && !micEnabled;

    final (IconData icon, Color bg, VoidCallback? onTap) = hasText
        ? (Icons.arrow_upward_rounded, p.actionFill, onSend)
        : isRecording
            ? (Icons.stop_rounded, p.accent, onVoiceEnd)
            : micDisabled
                ? (Icons.mic, p.textMuted, null)
                : (Icons.mic, p.actionFill, onVoiceStart);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isRecording ? 1.12 : 1,
        duration: AppDurations.fast,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(icon, color: p.onAction),
        ),
      ),
    );
  }
}
