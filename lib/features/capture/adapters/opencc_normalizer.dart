import 'package:flutter_open_chinese_convert/flutter_open_chinese_convert.dart';

import '../ports.dart';

/// [Normalizer] 實作:OpenCC `S2TWp`(簡→繁,並做台灣慣用詞轉換,
/// 例:软件→軟體、鼠标→滑鼠)。whisper 常吐簡體,這層是繁中台灣化的保底。
class OpenccNormalizer implements Normalizer {
  @override
  Future<String> normalize(String text) {
    if (text.isEmpty) return Future.value(text);
    return ChineseConverter.convert(text, S2TWp(), inBackground: true);
  }
}
