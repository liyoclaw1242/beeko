import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/database_provider.dart';
import '../../core/design/theme/app_palette.dart';
import '../capture/capture_state.dart';
import '../commands/command.dart';
import 'chat_message.dart';
import 'chat_repo.dart';

final chatRepoProvider = Provider<ChatRepo>((ref) {
  final repo = ChatRepo(ref.watch(databaseProvider));
  repo.seedIfEmpty(); // 首次放招呼訊息(fire-and-forget;串流會自動帶出)
  return repo;
});

/// 訊息來源:DB 串流(寫入即自動更新畫面)。
final messagesProvider = StreamProvider<List<ChatMessage>>(
  (ref) => ref.watch(chatRepoProvider).watch(),
);

final chatControllerProvider = Provider<ChatController>(
  (ref) => ChatController(ref.watch(chatRepoProvider)),
);

/// 吉祥物心情(骨架先固定 calm;之後由 DailyStats 推導)。
final mascotMoodProvider = Provider<MascotMood>((ref) => MascotMood.calm);

/// 寫入動作 + 把捕捉狀態機快照翻譯成訊息。狀態(訊息清單)在 DB,不在這裡。
class ChatController {
  ChatController(this._repo);
  final ChatRepo _repo;

  // 進行中的語音訊息 id(辨識中 → 完成/失敗 都更新同一則)
  int? _pendingVoiceId;

  Future<void> sendText(String raw) async {
    final t = raw.trim();
    if (t.isEmpty) return;
    await _repo.addUserText(t);
    // `/指令` → 卡片;否則罐頭回覆(之後接本地 LLM)
    final cmd = CommandInterpreter.parse(t);
    if (cmd != null) {
      await _repo.addCommandCard(cmd.key);
    } else if (t.startsWith('/')) {
      await _repo.addBeekoText('我還看不懂這個指令耶,試試 /今天 /待辦 /回顧?');
    } else {
      await _repo.addBeekoText(_cannedReply(t));
    }
  }

  /// 常用功能面板點選 → 等同對 Beeko 說 `/指令`,再回卡片。
  Future<void> runCommand(BeekoCommand c) async {
    await _repo.addUserText(c.slash);
    await _repo.addCommandCard(c.key);
  }

  /// 由 ChatScreen 監聽 capture snapshot 後呼叫。
  Future<void> onCapture(CaptureSnapshot s) async {
    switch (s.status) {
      case CaptureStatus.transcribing:
        _pendingVoiceId ??= await _repo.addVoicePending();

      case CaptureStatus.ready:
        final id = _pendingVoiceId;
        final text = s.transcript;
        if (id != null && text != null) {
          await _repo.updateMessage(id, text: text, status: MessageStatus.sent);
          await _repo.addBeekoTaskCard(text);
          _pendingVoiceId = null;
        }

      case CaptureStatus.failed:
        final id = _pendingVoiceId;
        final msg = _failText(s.failure);
        if (id != null) {
          await _repo.updateMessage(id,
              text: msg, status: MessageStatus.failed);
          _pendingVoiceId = null;
        } else {
          await _repo.addSystem(msg);
        }

      case CaptureStatus.idle:
      case CaptureStatus.recording:
      case CaptureStatus.persisting:
      case CaptureStatus.parsing:
      case CaptureStatus.proposed:
        break;
    }
  }

  String _cannedReply(String t) {
    if (t.contains('今天')) return '今天有 2 件待辦、1 件快到期。要我列出來嗎?';
    if (t.startsWith('/')) return '指令收到(之後會接上本地 LLM 來理解自然語言)。';
    return '記下來了!想設提醒的話跟我說時間就好。';
  }

  String _failText(CaptureFailure f) => switch (f) {
        CaptureFailure.permission => '需要麥克風權限才能錄音,請到系統設定開啟。',
        CaptureFailure.transcribe => '辨識失敗了,稍後再試一次?',
        CaptureFailure.empty => '沒聽清楚,要再說一次嗎?',
        CaptureFailure.recording => '錄音啟動失敗。',
        CaptureFailure.persist => '存檔失敗。',
        CaptureFailure.parse => '解析失敗。',
        CaptureFailure.none => '發生未知狀況。',
      };
}
