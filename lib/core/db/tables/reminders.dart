import 'package:drift/drift.dart';

import '../converters/enums.dart';
import 'tasks.dart';

/// 提醒。一個 Task 可有多個提醒，驅動本地推播（flutter_local_notifications）。
class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get taskId =>
      integer().references(Tasks, #id, onDelete: KeyAction.cascade)();

  DateTimeColumn get remindAt => dateTime()();
  TextColumn get recurrenceRule => text().nullable()(); // RRULE，null = 單次

  // 對應 OS 通知 id，用來取消 / 重排
  IntColumn get osNotificationId => integer().nullable()();

  IntColumn get status =>
      intEnum<ReminderStatus>().withDefault(const Constant(0))(); // scheduled

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
