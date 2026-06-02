import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mochi/core/db/database.dart';
import 'package:mochi/core/db/database_provider.dart';
import 'package:mochi/core/design/theme/app_theme.dart';
import 'package:mochi/features/capture/capture_providers.dart';
import 'package:mochi/features/chat/chat_screen.dart';

void main() {
  testWidgets('聊天主畫面能建起來,顯示 Beeko 與招呼訊息(用記憶體 DB)', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // 記憶體 DB:不碰 SQLCipher 加密檔 / Keychain
          databaseProvider.overrideWith((ref) {
            final db = AppDatabase.forTesting(NativeDatabase.memory());
            ref.onDispose(db.close);
            return db;
          }),
          // 模型視為已就緒:避免測試觸發真實下載
          modelDownloadProvider.overrideWith((ref) => Stream.value(1.0)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const ChatScreen(),
        ),
      ),
    );
    // 讓記憶體 DB 的 seed 寫入 + 串流發射 + 自動捲動動畫都跑完(抽乾計時器)
    await tester.pump(); // 初始 frame(AsyncLoading)
    await tester.pump(const Duration(seconds: 1)); // seed 發射 + animateTo 完成
    await tester.pump(const Duration(seconds: 1)); // 抽乾後續

    // 常駐 Beeko 標題
    expect(find.text('Beeko'), findsOneWidget);
    expect(find.text('點點我打開常用功能'), findsOneWidget);
    // seed 招呼訊息(從 DB 串流帶出)
    expect(find.textContaining('我是 Beeko'), findsOneWidget);
    // 輸入列提示
    expect(find.text('跟 Beeko 說點什麼…'), findsOneWidget);

    // 主動卸載 → 觸發 drift 串流關閉 + DB close,並 pump 抽乾其 timer,
    // 避免 teardown 時殘留 timer 觸發 !timersPending(drift+flutter_test 已知情況)。
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 50));
  });
}
