import 'dart:async';

import 'package:flutter/foundation.dart';

import 'capture_state.dart';
import 'ports.dart';

/// 捕捉流程狀態機(純邏輯,可單元測試)。
///
/// 流程:recording → persisting → transcribing(自動重試 ≤max)→ ready
///       → (使用者主動) parsing → proposed。失敗進 failed,可重試。
///
/// 副作用全走注入的 ports;退避延遲也可注入(測試用 no-op),所以整支不需裝置即可測。
class CaptureMachine extends ChangeNotifier {
  CaptureMachine({
    required Recorder recorder,
    required Transcriber transcriber,
    required Normalizer normalizer,
    AiParser? aiParser,
    int maxTranscribeRetries = 3,
    Future<void> Function(int attempt)? backoff,
  })  : _recorder = recorder,
        _transcriber = transcriber,
        _normalizer = normalizer,
        _aiParser = aiParser,
        _maxRetries = maxTranscribeRetries,
        _backoff = backoff ?? _defaultBackoff;

  final Recorder _recorder;
  final Transcriber _transcriber;
  final Normalizer _normalizer;
  final AiParser? _aiParser;
  final int _maxRetries;
  final Future<void> Function(int attempt) _backoff;

  final _controller = StreamController<CaptureSnapshot>.broadcast();

  /// 給 UI 監聽的快照流(也可用 ChangeNotifier + [snapshot])。
  Stream<CaptureSnapshot> get stream => _controller.stream;

  CaptureSnapshot _snapshot = CaptureSnapshot.idle;
  CaptureSnapshot get snapshot => _snapshot;

  void _emit(CaptureSnapshot s) {
    _snapshot = s;
    if (!_controller.isClosed) _controller.add(s);
    notifyListeners();
  }

  // ── 前景:錄音 ───────────────────────────────────
  Future<void> startRecording() async {
    if (_snapshot.status == CaptureStatus.recording) return;
    final ok = await _recorder.hasPermission();
    if (!ok) {
      _emit(const CaptureSnapshot(
        status: CaptureStatus.failed,
        failure: CaptureFailure.permission,
      ));
      return;
    }
    try {
      await _recorder.start();
    } catch (_) {
      _emit(const CaptureSnapshot(
        status: CaptureStatus.failed,
        failure: CaptureFailure.recording,
      ));
      return;
    }
    _emit(const CaptureSnapshot(status: CaptureStatus.recording));
  }

  Future<void> cancelRecording() async {
    if (_snapshot.status != CaptureStatus.recording) return;
    try {
      await _recorder.cancel();
    } catch (_) {/* 忽略取消失敗 */}
    _emit(CaptureSnapshot.idle);
  }

  Future<void> stopRecording() async {
    if (_snapshot.status != CaptureStatus.recording) return;
    _emit(_snapshot.copyWith(status: CaptureStatus.persisting));

    RecordedAudio? audio;
    try {
      audio = await _recorder.stop();
    } catch (_) {
      _emit(const CaptureSnapshot(
        status: CaptureStatus.failed,
        failure: CaptureFailure.persist,
      ));
      return;
    }
    if (audio == null) {
      _emit(CaptureSnapshot.idle); // 沒錄到東西
      return;
    }
    _emit(CaptureSnapshot(
      status: CaptureStatus.transcribing,
      audioPath: audio.path,
      durationMs: audio.durationMs,
    ));
    await _runTranscribe();
  }

  // ── 背景:辨識(含自動重試 + 退避)─────────────────
  Future<void> _runTranscribe() async {
    final audio = _snapshot.audioPath;
    if (audio == null) return;

    for (var attempt = 1;; attempt++) {
      _emit(_snapshot.copyWith(
        status: CaptureStatus.transcribing,
        transcribeAttempts: attempt,
        failure: CaptureFailure.none,
      ));
      try {
        final raw = await _transcriber.transcribe(audio);
        final normalized = await _normalizer.normalize(raw);
        _emit(_snapshot.copyWith(
          status: CaptureStatus.ready,
          rawTranscript: raw,
          transcript: normalized,
        ));
        return;
      } on TranscriptionEmpty {
        // 沒聽清楚 → 不重試,直接結束
        _emit(_snapshot.copyWith(
          status: CaptureStatus.failed,
          failure: CaptureFailure.empty,
        ));
        return;
      } catch (_) {
        if (attempt >= _maxRetries) {
          _emit(_snapshot.copyWith(
            status: CaptureStatus.failed,
            failure: CaptureFailure.transcribe,
          ));
          return;
        }
        await _backoff(attempt);
      }
    }
  }

  /// 使用者手動重試辨識(用盡重試後)。
  Future<void> retryTranscribe() async {
    if (_snapshot.status != CaptureStatus.failed ||
        _snapshot.failure != CaptureFailure.transcribe ||
        _snapshot.audioPath == null) {
      return;
    }
    await _runTranscribe();
  }

  // ── 可選:送 AI 解析(預設不自動、不自動重試)──────
  Future<void> requestAiParse() async {
    final parser = _aiParser;
    final text = _snapshot.transcript;
    if (parser == null ||
        text == null ||
        _snapshot.status != CaptureStatus.ready) {
      return;
    }
    _emit(_snapshot.copyWith(status: CaptureStatus.parsing));
    try {
      final proposal = await parser.parse(text);
      _emit(_snapshot.copyWith(
        status: CaptureStatus.proposed,
        proposal: proposal,
      ));
    } catch (_) {
      _emit(_snapshot.copyWith(
        status: CaptureStatus.ready,
        failure: CaptureFailure.parse,
      ));
    }
  }

  /// 回到待命(整理完一筆後)。
  void reset() => _emit(CaptureSnapshot.idle);

  static Future<void> _defaultBackoff(int attempt) =>
      Future<void>.delayed(Duration(milliseconds: 300 * (1 << (attempt - 1))));

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }
}
