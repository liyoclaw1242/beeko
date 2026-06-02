import 'package:drift/drift.dart';

import '../converters/enums.dart';

/// 原始 inbox 項目。按下錄音即產生，STT / AI 在背景補上欄位。
/// **聲音永不出機**：只存本地加密目錄的檔案路徑，DB 不存 blob。
class Captures extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get source => intEnum<CaptureSource>()();

  // 原始音訊（本地檔案路徑；辨識完成後可選擇刪檔省空間）
  TextColumn get audioPath => text().nullable()();
  IntColumn get audioDurationMs => integer().nullable()();

  // STT 結果
  TextColumn get transcript => text().nullable()(); // whisper 原始輸出
  TextColumn get transcriptNormalized =>
      text().nullable()(); // OpenCC s2twp 後（給使用者看）
  IntColumn get sttStatus =>
      intEnum<SttStatus>().withDefault(const Constant(0))(); // pending
  TextColumn get sttModel => text().nullable()(); // e.g. "small-q5_1"
  TextColumn get detectedLang => text().nullable()(); // zh / en / mixed

  // AI 解析（送出去的只有文字；預設不送）
  IntColumn get aiParseStatus =>
      intEnum<AiParseStatus>().withDefault(const Constant(0))(); // notRequested
  TextColumn get aiRawResponse => text().nullable()(); // 原始 JSON，可重放

  // 兩段式生命週期
  IntColumn get stage =>
      intEnum<CaptureStage>().withDefault(const Constant(0))(); // inbox

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
