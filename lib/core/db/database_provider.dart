import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';

/// 全域唯一的加密資料庫實例。
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
