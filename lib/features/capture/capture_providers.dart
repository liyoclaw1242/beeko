import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'adapters/opencc_normalizer.dart';
import 'adapters/record_recorder.dart';
import 'adapters/whisper_transcriber.dart';
import 'capture_machine.dart';
import 'capture_state.dart';
import 'model_manager.dart';
import 'ports.dart';

/// 真實 adapter 綁定(測試可 override 這些 provider 注入 fake)。
final recorderProvider = Provider<Recorder>((ref) => RecordRecorder());
final transcriberProvider =
    Provider<Transcriber>((ref) => WhisperTranscriber());
final normalizerProvider = Provider<Normalizer>((ref) => OpenccNormalizer());

/// 捕捉狀態機(組裝 ports)。
final captureMachineProvider = Provider<CaptureMachine>((ref) {
  final machine = CaptureMachine(
    recorder: ref.watch(recorderProvider),
    transcriber: ref.watch(transcriberProvider),
    normalizer: ref.watch(normalizerProvider),
    // aiParser: 之後接 LLM 再注入
  );
  ref.onDispose(machine.dispose);
  return machine;
});

/// 快照流,給 UI 監聽。
final captureSnapshotProvider = StreamProvider<CaptureSnapshot>((ref) {
  return ref.watch(captureMachineProvider).stream;
});

/// whisper 模型下載管理。
final modelManagerProvider = Provider<ModelManager>((ref) => ModelManager());

/// 模型下載進度(0~1)。被監聽時自動在背景開始下載 → 首次進入即預抓。
final modelDownloadProvider = StreamProvider<double>((ref) async* {
  final mgr = ref.watch(modelManagerProvider);
  if (await mgr.isReady()) {
    yield 1.0;
    return;
  }
  yield* mgr.download();
});
