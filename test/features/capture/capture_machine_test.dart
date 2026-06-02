// 純 Dart 單元測試:用假 port 驗證捕捉狀態機的轉移與重試,不需裝置。
// 跑法:flutter test test/features/capture/capture_machine_test.dart
import 'package:flutter_test/flutter_test.dart';

import 'package:mochi/features/capture/capture_machine.dart';
import 'package:mochi/features/capture/capture_state.dart';
import 'package:mochi/features/capture/ports.dart';

// ── 假 port ──────────────────────────────────────
class FakeRecorder implements Recorder {
  FakeRecorder(
      {this.permission = true,
      this.result = const RecordedAudio(path: '/tmp/a.wav', durationMs: 1200)});
  bool permission;
  RecordedAudio? result;
  bool startCalled = false;
  bool cancelCalled = false;

  @override
  Future<bool> hasPermission() async => permission;
  @override
  Future<void> start() async => startCalled = true;
  @override
  Future<RecordedAudio?> stop() async => result;
  @override
  Future<void> cancel() async => cancelCalled = true;
}

class FakeTranscriber implements Transcriber {
  FakeTranscriber({
    this.failTimes = 0,
    this.empty = false,
    this.text = '今天下午三點打给房东',
  });
  int failTimes;
  bool empty;
  String text;
  int calls = 0;

  @override
  Future<String> transcribe(String audioPath) async {
    calls++;
    if (empty) throw const TranscriptionEmpty();
    if (calls <= failTimes) throw Exception('boom');
    return text;
  }
}

class FakeNormalizer implements Normalizer {
  // 假裝 s2twp:把幾個簡體詞轉繁台灣
  @override
  Future<String> normalize(String text) async =>
      text.replaceAll('给', '給').replaceAll('房东', '房東');
}

CaptureMachine build({FakeRecorder? rec, FakeTranscriber? tr}) =>
    CaptureMachine(
      recorder: rec ?? FakeRecorder(),
      transcriber: tr ?? FakeTranscriber(),
      normalizer: FakeNormalizer(),
      backoff: (_) async {}, // 測試不等待
    );

void main() {
  group('CaptureMachine', () {
    test('錄音 → 停止 → 辨識成功 → ready,並做 s2twp 正規化', () async {
      final m = build();
      await m.startRecording();
      expect(m.snapshot.status, CaptureStatus.recording);

      await m.stopRecording();
      expect(m.snapshot.status, CaptureStatus.ready);
      expect(m.snapshot.rawTranscript, '今天下午三點打给房东');
      expect(m.snapshot.transcript, '今天下午三點打給房東'); // 正規化後
    });

    test('沒有麥克風權限 → failed(permission)', () async {
      final m = build(rec: FakeRecorder(permission: false));
      await m.startRecording();
      expect(m.snapshot.status, CaptureStatus.failed);
      expect(m.snapshot.failure, CaptureFailure.permission);
    });

    test('辨識前兩次失敗、第三次成功 → ready,attempts=3', () async {
      final tr = FakeTranscriber(failTimes: 2);
      final m = build(tr: tr);
      await m.startRecording();
      await m.stopRecording();
      expect(m.snapshot.status, CaptureStatus.ready);
      expect(m.snapshot.transcribeAttempts, 3);
      expect(tr.calls, 3);
    });

    test('辨識持續失敗 → failed(transcribe),用盡重試', () async {
      final tr = FakeTranscriber(failTimes: 99);
      final m = build(tr: tr);
      await m.startRecording();
      await m.stopRecording();
      expect(m.snapshot.status, CaptureStatus.failed);
      expect(m.snapshot.failure, CaptureFailure.transcribe);
      expect(tr.calls, 3); // maxTranscribeRetries 預設 3
    });

    test('辨識為空(沒聽清楚)→ failed(empty),不重試(只呼叫 1 次)', () async {
      final tr = FakeTranscriber(empty: true);
      final m = build(tr: tr);
      await m.startRecording();
      await m.stopRecording();
      expect(m.snapshot.status, CaptureStatus.failed);
      expect(m.snapshot.failure, CaptureFailure.empty);
      expect(tr.calls, 1); // 不重試
    });

    test('沒錄到東西(stop 回 null)→ 回 idle', () async {
      final m = build(rec: FakeRecorder(result: null));
      await m.startRecording();
      await m.stopRecording();
      expect(m.snapshot.status, CaptureStatus.idle);
    });

    test('取消錄音 → idle 且呼叫 recorder.cancel', () async {
      final rec = FakeRecorder();
      final m = build(rec: rec);
      await m.startRecording();
      await m.cancelRecording();
      expect(m.snapshot.status, CaptureStatus.idle);
      expect(rec.cancelCalled, true);
    });
  });
}
