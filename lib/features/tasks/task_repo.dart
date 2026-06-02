import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/converters/enums.dart';
import '../../core/db/database.dart';
import '../../core/db/database_provider.dart';

/// 待辦讀寫(給指令卡片用)。
class TaskRepo {
  TaskRepo(this._db);
  final AppDatabase _db;

  Stream<List<Task>> watchAll() =>
      (_db.select(_db.tasks)..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch();

  /// 切換完成狀態(卡片裡點一下打勾)。
  Future<void> toggle(int id) async {
    final task = await (_db.select(
      _db.tasks,
    )..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (task == null) return;
    final done = task.status == TaskStatus.done;
    await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        status: Value(done ? TaskStatus.pending : TaskStatus.done),
        completedAt: Value(done ? null : DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}

final taskRepoProvider = Provider<TaskRepo>(
  (ref) => TaskRepo(ref.watch(databaseProvider)),
);

/// 所有待辦串流(卡片從這裡即時算 today / pending / 統計)。
final allTasksProvider = StreamProvider<List<Task>>(
  (ref) => ref.watch(taskRepoProvider).watchAll(),
);
