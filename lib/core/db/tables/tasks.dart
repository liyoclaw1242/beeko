import 'package:drift/drift.dart';

import '../converters/enums.dart';
import 'captures.dart';

/// 結構化待辦。一個 Capture 可整理成 0..N 個 Task。
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();

  // 來源 Capture（手動建立則為 null）
  IntColumn get captureId => integer()
      .nullable()
      .references(Captures, #id, onDelete: KeyAction.setNull)();

  TextColumn get title => text().withLength(min: 1, max: 500)();
  TextColumn get notes => text().nullable()();

  IntColumn get status =>
      intEnum<TaskStatus>().withDefault(const Constant(0))(); // pending
  IntColumn get source => intEnum<TaskSource>()();

  DateTimeColumn get dueAt => dateTime().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  IntColumn get priority => integer().nullable()(); // 0..3，null = 無

  // AI 解析審核：AI 產出的 task 預設 needsReview=true，使用者確認前可改
  BoolColumn get needsReview => boolean().withDefault(const Constant(false))();
  RealColumn get aiConfidence => real().nullable()(); // 審核 UI 排序用

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
