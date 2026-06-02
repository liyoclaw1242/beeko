import 'package:flutter/foundation.dart';

import 'ports.dart';

/// 捕捉流程的執行期狀態(machine 的「腦」狀態,跟 DB 的 SttStatus 分開)。
enum CaptureStatus {
  idle,
  recording,
  persisting,
  transcribing,
  ready, // 文字就緒
  parsing, // 送 AI 解析中
  proposed, // AI 給出結構化提案
  failed,
}

/// 失敗發生在哪一段(驅動重試/錯誤 UI)。
enum CaptureFailure {
  none,
  permission,
  recording,
  persist,
  transcribe,
  parse,
  empty, // 辨識為空(沒聽清楚)
}

@immutable
class CaptureSnapshot {
  const CaptureSnapshot({
    this.status = CaptureStatus.idle,
    this.audioPath,
    this.durationMs,
    this.rawTranscript,
    this.transcript,
    this.failure = CaptureFailure.none,
    this.transcribeAttempts = 0,
    this.proposal,
  });

  final CaptureStatus status;
  final String? audioPath;
  final int? durationMs;
  final String? rawTranscript; // whisper 原始
  final String? transcript; // OpenCC s2twp 後（給使用者看）
  final CaptureFailure failure;
  final int transcribeAttempts;
  final AiProposal? proposal;

  static const idle = CaptureSnapshot();

  bool get isBusy =>
      status == CaptureStatus.recording ||
      status == CaptureStatus.persisting ||
      status == CaptureStatus.transcribing ||
      status == CaptureStatus.parsing;

  CaptureSnapshot copyWith({
    CaptureStatus? status,
    String? audioPath,
    int? durationMs,
    String? rawTranscript,
    String? transcript,
    CaptureFailure? failure,
    int? transcribeAttempts,
    AiProposal? proposal,
  }) {
    return CaptureSnapshot(
      status: status ?? this.status,
      audioPath: audioPath ?? this.audioPath,
      durationMs: durationMs ?? this.durationMs,
      rawTranscript: rawTranscript ?? this.rawTranscript,
      transcript: transcript ?? this.transcript,
      failure: failure ?? this.failure,
      transcribeAttempts: transcribeAttempts ?? this.transcribeAttempts,
      proposal: proposal ?? this.proposal,
    );
  }
}
