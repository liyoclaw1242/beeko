import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../ports.dart';

/// [Recorder] 實作:record 7.x → 16kHz mono WAV(whisper 最佳輸入)。
class RecordRecorder implements Recorder {
  final AudioRecorder _rec = AudioRecorder();
  String? _path;
  DateTime? _startedAt;

  @override
  Future<bool> hasPermission() => _rec.hasPermission();

  @override
  Future<void> start() async {
    final dir = await getTemporaryDirectory();
    final path = p.join(
      dir.path,
      'capture_${DateTime.now().millisecondsSinceEpoch}.wav',
    );
    _path = path;
    _startedAt = DateTime.now();
    await _rec.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
      ),
      path: path,
    );
  }

  @override
  Future<RecordedAudio?> stop() async {
    final resultPath = await _rec.stop();
    final path = resultPath ?? _path;
    if (path == null) return null;
    final ms = _startedAt == null
        ? 0
        : DateTime.now().difference(_startedAt!).inMilliseconds;
    return RecordedAudio(path: path, durationMs: ms);
  }

  @override
  Future<void> cancel() => _rec.cancel();
}
