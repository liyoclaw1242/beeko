import 'package:drift/drift.dart';

import '../converters/enums.dart';
import 'captures.dart';
import 'tasks.dart';

/// 聊天訊息流 —— app 的主軸(方案 B)。
/// 對話本身就是資料來源,capture / task 是被訊息引用 / 內嵌的東西。
/// 之後接本地 LLM 時,這張表就是它的對話歷史(上下文)。
class Messages extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get role => intEnum<MessageRole>()(); // user / beeko / system
  IntColumn get kind => intEnum<MessageKind>()(); // text / voice / taskCard ...

  // 欄位不可叫 `text`（與 drift 的 Table.text() 建構方法撞名）→ 用 content
  TextColumn get content => text().nullable()(); // 語音則放辨識後文字

  // 這則語音 → 連到那筆 capture（沿用捕捉流程）
  IntColumn get captureId => integer()
      .nullable()
      .references(Captures, #id, onDelete: KeyAction.setNull)();

  // 內嵌一張 task 卡片
  IntColumn get taskId => integer()
      .nullable()
      .references(Tasks, #id, onDelete: KeyAction.setNull)();

  IntColumn get status =>
      intEnum<MessageStatus>().withDefault(const Constant(1))(); // sent

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
