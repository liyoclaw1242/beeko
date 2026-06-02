import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:whisper_ggml/whisper_ggml.dart';

/// 管理 whisper 模型的「首次下載」,並提供進度。
///
/// 路徑刻意對齊 whisper_ggml 的 WhisperController(Android 用
/// applicationSupport,其他用 library,檔名 `ggml-<model>.bin`),
/// 這樣下載完 whisper 直接沿用、不會重抓。
class ModelManager {
  ModelManager({this.model = WhisperModel.base});
  final WhisperModel model;

  Future<String> modelPath() async {
    final dir = Platform.isAndroid
        ? await getApplicationSupportDirectory()
        : await getLibraryDirectory();
    return p.join(dir.path, 'ggml-${model.modelName}.bin');
  }

  Future<bool> isReady() async => File(await modelPath()).exists();

  /// 串流回傳下載進度 0.0~1.0。已存在則直接 yield 1.0。
  /// 用 `.part` 暫存檔,完成才 rename,避免中斷留下半截檔。
  Stream<double> download() async* {
    final path = await modelPath();
    if (await File(path).exists()) {
      yield 1.0;
      return;
    }
    final part = File('$path.part');
    final client = HttpClient();
    try {
      final request = await client.getUrl(model.modelUri);
      final response = await request.close();
      final total = response.contentLength;
      var received = 0;
      final sink = part.openWrite();
      await for (final chunk in response) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) yield received / total;
      }
      await sink.flush();
      await sink.close();
      await part.rename(path);
      yield 1.0;
    } finally {
      client.close();
      if (await part.exists()) {
        await part.delete().catchError((_) => part); // 清掉半截檔
      }
    }
  }
}
