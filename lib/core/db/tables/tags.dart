import 'package:drift/drift.dart';

import 'tasks.dart';

/// 標籤（先用 tag，比 project 彈性；要 GTD 的 project/context 再擴表）。
class Tags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get color => text().nullable()(); // hex
}

/// Task ↔ Tag 多對多。
class TaskTags extends Table {
  IntColumn get taskId =>
      integer().references(Tasks, #id, onDelete: KeyAction.cascade)();
  IntColumn get tagId =>
      integer().references(Tags, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {taskId, tagId};
}
