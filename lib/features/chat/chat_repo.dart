import 'package:drift/drift.dart';

import '../../core/db/converters/enums.dart';
import '../../core/db/database.dart';
import 'chat_message.dart';

/// 聊天訊息的持久化(方案 B:對話即資料來源)。
/// 讀:join messages + tasks → [ChatMessage] 串流(drift 自動隨寫入更新)。
/// 寫:使用者文字、語音佔位、辨識結果、task 卡片、系統訊息。
class ChatRepo {
  ChatRepo(this._db);
  final AppDatabase _db;

  Stream<List<ChatMessage>> watch() {
    final query = _db.select(_db.messages).join([
      leftOuterJoin(_db.tasks, _db.tasks.id.equalsExp(_db.messages.taskId)),
    ])
      ..orderBy([
        OrderingTerm.asc(_db.messages.createdAt),
        OrderingTerm.asc(_db.messages.id),
      ]);
    return query.watch().map((rows) {
      return rows.map((row) {
        return _map(
          row.readTable(_db.messages),
          row.readTableOrNull(_db.tasks),
        );
      }).toList();
    });
  }

  ChatMessage _map(Message m, Task? t) {
    return ChatMessage(
      id: m.id.toString(),
      role: m.role,
      kind: m.kind,
      createdAt: m.createdAt,
      text: m.content,
      status: m.status,
      task: t == null
          ? null
          : TaskCardData(
              title: t.title,
              dueLabel: t.dueAt == null ? null : _fmtDue(t.dueAt!),
              done: t.status == TaskStatus.done,
            ),
    );
  }

  Future<void> addUserText(String text) =>
      _db.into(_db.messages).insert(MessagesCompanion.insert(
            role: MessageRole.user,
            kind: MessageKind.text,
            content: Value(text),
          ));

  Future<void> addBeekoText(String text) =>
      _db.into(_db.messages).insert(MessagesCompanion.insert(
            role: MessageRole.beeko,
            kind: MessageKind.text,
            content: Value(text),
          ));

  Future<void> addSystem(String text) =>
      _db.into(_db.messages).insert(MessagesCompanion.insert(
            role: MessageRole.system,
            kind: MessageKind.text,
            content: Value(text),
          ));

  /// Beeko 回一張指令卡片(content 存指令 key,卡片即時查 DB 渲染)。
  Future<void> addCommandCard(String commandKey) =>
      _db.into(_db.messages).insert(MessagesCompanion.insert(
            role: MessageRole.beeko,
            kind: MessageKind.commandCard,
            content: Value(commandKey),
          ));

  /// 語音「辨識中…」佔位,回傳訊息 id 以便辨識完成後更新。
  Future<int> addVoicePending() =>
      _db.into(_db.messages).insert(MessagesCompanion.insert(
            role: MessageRole.user,
            kind: MessageKind.voice,
            content: const Value('辨識中…'),
            status: const Value(MessageStatus.sending),
          ));

  Future<void> updateMessage(
    int id, {
    String? text,
    MessageStatus? status,
  }) =>
      (_db.update(_db.messages)..where((t) => t.id.equals(id))).write(
        MessagesCompanion(
          content: text == null ? const Value.absent() : Value(text),
          status: status == null ? const Value.absent() : Value(status),
        ),
      );

  /// 建立 Task + 一則內嵌 task 卡片的 Beeko 訊息。
  Future<void> addBeekoTaskCard(
    String title, {
    DateTime? dueAt,
    String reply = '幫你記下這件 👍',
  }) async {
    final taskId = await _db.into(_db.tasks).insert(TasksCompanion.insert(
          title: title,
          source: TaskSource.voice,
          dueAt: Value(dueAt),
        ));
    await _db.into(_db.messages).insert(MessagesCompanion.insert(
          role: MessageRole.beeko,
          kind: MessageKind.taskCard,
          content: Value(reply),
          taskId: Value(taskId),
        ));
  }

  /// 首次啟動(DB 空)時放一則招呼訊息。
  Future<void> seedIfEmpty() async {
    final existing = await (_db.select(_db.messages)..limit(1)).get();
    if (existing.isNotEmpty) return;
    await addBeekoText('嗨,我是 Beeko 🐝 你的本地小助手。\n點下面的麥克風跟我說,或直接打字都行。');
  }

  String _fmtDue(DateTime d) =>
      '${d.month}/${d.day} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
