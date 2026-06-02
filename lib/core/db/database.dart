import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';

import 'converters/enums.dart'; // 讓產生的 database.g.dart 能解析列舉型別
import 'tables/captures.dart';
import 'tables/daily_stats.dart';
import 'tables/messages.dart';
import 'tables/reminders.dart';
import 'tables/tags.dart';
import 'tables/tasks.dart';

part 'database.g.dart'; // ← build_runner 產生（執行 `dart run build_runner build`）

@DriftDatabase(
  tables: [Captures, Tasks, Reminders, Tags, TaskTags, DailyStats, Messages],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// 測試用:注入記憶體 executor(`NativeDatabase.memory()`),不碰加密檔/Keychain。
  AppDatabase.forTesting(super.e);

  /// ⚠️ schema 改動就 +1，並在 [migration] 補對應 ALTER。
  /// 建議搭配 `dart run drift_dev make-migrations` 產生 golden 驗證，
  /// 避免破壞使用者本地資料。
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // 之後逐版在這裡寫遷移，例如：
          // if (from < 2) await m.addColumn(tasks, tasks.someNewCol);
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

/// DB 加密金鑰：首次產生隨機 32 bytes，存進系統 Keychain/Keystore。
const _secureStore = FlutterSecureStorage(
  aOptions: AndroidOptions(encryptedSharedPreferences: true),
  iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
);
const _dbKeyName = 'mochi_db_key_v1';

Future<String> _readOrCreateKey() async {
  final existing = await _secureStore.read(key: _dbKeyName);
  if (existing != null) return existing;
  // 32 bytes 高熵金鑰（hex）。用 Random.secure，不必為了亂數去開 sqlite3。
  final rnd = Random.secure();
  final key = List.generate(
    32,
    (_) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
  await _secureStore.write(key: _dbKeyName, value: key);
  return key;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    // Android：讓 sqlite3 套件改開 libsqlcipher.so（否則會去找 libsqlite3.so 失敗）。
    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();
      open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
    }
    // iOS/macOS：sqlcipher 靜態連結，預設 process() 即可找到符號。

    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'mochi.db.enc'));
    final key = await _readOrCreateKey();

    // 用同 isolate 的 NativeDatabase（非 createInBackground），
    // 確保上面的 open override 生效於實際開檔的 isolate。
    return NativeDatabase(
      file,
      // SQLCipher：開檔即下金鑰。
      setup: (rawDb) {
        rawDb.execute("PRAGMA key = '$key';");
        // 驗證 SQLCipher 生效（空結果代表沒接到 SQLCipher）。
        final cipher = rawDb.select('PRAGMA cipher_version;');
        assert(
            cipher.isNotEmpty, 'SQLCipher 未生效：請確認 sqlcipher_flutter_libs 連結。');
      },
    );
  });
}
