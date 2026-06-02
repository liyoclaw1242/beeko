import '../../core/db/converters/enums.dart';

export '../../core/db/converters/enums.dart'
    show MessageRole, MessageKind, MessageStatus;

/// 內嵌在訊息裡的 task 卡片資料(UI 用的精簡投影)。
class TaskCardData {
  const TaskCardData({
    required this.title,
    this.dueLabel,
    this.done = false,
  });

  final String title;
  final String? dueLabel;
  final bool done;
}

/// 聊天訊息的「領域/UI 模型」。
///
/// 目前骨架用它 + 假資料驅動畫面;接 DB 後由 `messages` 列 map 成這個型別,
/// UI 不用改(repo 負責轉換)。
class ChatMessage {
  ChatMessage({
    required this.id,
    required this.role,
    required this.kind,
    required this.createdAt,
    this.text,
    this.status = MessageStatus.sent,
    this.task,
  });

  final String id;
  final MessageRole role;
  final MessageKind kind;
  final DateTime createdAt;
  final String? text;
  final MessageStatus status;
  final TaskCardData? task;

  bool get isUser => role == MessageRole.user;
  bool get isBeeko => role == MessageRole.beeko;
  bool get isSystem => role == MessageRole.system;

  ChatMessage copyWith(
      {String? text, MessageStatus? status, TaskCardData? task}) {
    return ChatMessage(
      id: id,
      role: role,
      kind: kind,
      createdAt: createdAt,
      text: text ?? this.text,
      status: status ?? this.status,
      task: task ?? this.task,
    );
  }
}
