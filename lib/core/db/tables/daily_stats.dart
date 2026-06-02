import 'package:drift/drift.dart';

/// 每日統計快照 —— 回顧視圖 + 吉祥物心情的資料來源。
/// 用 yyyy-MM-dd 字串當主鍵，避開時區 / 重複問題。
class DailyStats extends Table {
  TextColumn get day => text()(); // "2026-06-02"

  IntColumn get created => integer().withDefault(const Constant(0))();
  IntColumn get completed => integer().withDefault(const Constant(0))();
  IntColumn get overdue => integer().withDefault(const Constant(0))();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {day};
}
