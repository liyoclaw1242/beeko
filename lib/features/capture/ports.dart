import 'package:flutter/foundation.dart';

/// 捕捉流程依賴的外部能力(ports)。machine 只認介面,真實實作在 adapters/。
/// 測試時注入 fake;之後換 whisper/LLM 不動 machine。

@immutable
class RecordedAudio {
  const RecordedAudio({required this.path, required this.durationMs});
  final String path;
  final int durationMs;
}

/// 錄音(前景)。實作:record 7.x → 16kHz mono WAV。
abstract interface class Recorder {
  Future<bool> hasPermission();
  Future<void> start();
  Future<RecordedAudio?> stop(); // null = 沒錄到東西
  Future<void> cancel();
}

/// 辨識結果為空(沒聽清楚 / 靜音)。**不該重試**,跟「真正的錯誤」區分。
class TranscriptionEmpty implements Exception {
  const TranscriptionEmpty();
}

/// 語音 → 文字。實作:whisper.cpp(whisper_ggml)。
/// 真正失敗丟一般例外(會重試);辨識為空丟 [TranscriptionEmpty](不重試)。
abstract interface class Transcriber {
  Future<String> transcribe(String audioPath);
}

/// 文字正規化。實作:OpenCC s2twp(簡→繁台灣化)。
abstract interface class Normalizer {
  Future<String> normalize(String text);
}

@immutable
class AiProposal {
  const AiProposal({this.taskTitle, this.dueAt, required this.raw});
  final String? taskTitle;
  final DateTime? dueAt;
  final String raw; // AI 原始回應(可重放)
}

/// 文字 → 結構化提案。實作:走 tunnel MCP(預設不送、使用者主動)。
/// 現階段先用本地 stub,介面不變,之後換本地 LLM adapter。
abstract interface class AiParser {
  Future<AiProposal> parse(String text);
}
