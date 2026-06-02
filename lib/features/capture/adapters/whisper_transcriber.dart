import 'package:whisper_ggml/whisper_ggml.dart';

import '../ports.dart';

/// [Transcriber] 實作:whisper.cpp(whisper_ggml)。
///
/// 預設 base(多語):手機上速度/繁中準確度的平衡點。首次呼叫會下載模型
/// (~142MB)到 app 支援目錄。small(~466MB)更準但手機上太慢。
/// 繁中偏置:whisper_ggml 的 TranscribeRequest 無 initial_prompt 欄位,
/// 因此用 `lang:'zh'` + 後續 OpenCC s2twp(見 OpenccNormalizer)達成繁中台灣化。
///
/// 註:whisper.transcribe 內部會用 ffmpeg 把音檔轉成 16kHz wav,
/// 我們的 Recorder 已直接產 16kHz wav,等於少一次轉檔成本。
class WhisperTranscriber implements Transcriber {
  WhisperTranscriber({this.model = WhisperModel.base});

  final WhisperModel model;
  final WhisperController _controller = WhisperController();

  /// 可在進入錄音畫面前先呼叫,避免第一次辨識卡在下載。
  Future<void> ensureModel() => _controller.downloadModel(model);

  @override
  Future<String> transcribe(String audioPath) async {
    await _controller.downloadModel(model); // 已存在則直接回傳路徑
    final result = await _controller.transcribe(
      model: model,
      audioPath: audioPath,
      lang: 'zh',
    );
    if (result == null) {
      throw Exception('whisper 辨識失敗'); // 真正的錯誤 → 會重試
    }
    final text = result.transcription.text.trim();
    if (text.isEmpty) {
      throw const TranscriptionEmpty(); // 沒聽清楚 → 不重試
    }
    return text;
  }
}
