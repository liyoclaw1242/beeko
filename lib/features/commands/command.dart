import 'package:flutter/material.dart';

/// Beeko 的指令。常用功能 = 對 Beeko 下 `/{command}` → 回一張卡片。
enum BeekoCommand { today, tasks, inbox, review, reminders, settings }

extension BeekoCommandX on BeekoCommand {
  String get key => name; // today / tasks / ...
  String get slash => '/$name';

  String get label => switch (this) {
        BeekoCommand.today => '今天',
        BeekoCommand.tasks => '所有待辦',
        BeekoCommand.inbox => '待整理',
        BeekoCommand.review => '回顧',
        BeekoCommand.reminders => '提醒',
        BeekoCommand.settings => '設定',
      };

  IconData get icon => switch (this) {
        BeekoCommand.today => Icons.today_outlined,
        BeekoCommand.tasks => Icons.checklist_rtl,
        BeekoCommand.inbox => Icons.inbox_outlined,
        BeekoCommand.review => Icons.insights_outlined,
        BeekoCommand.reminders => Icons.notifications_outlined,
        BeekoCommand.settings => Icons.settings_outlined,
      };
}

/// 規則式指令解譯(之後可換成本地 LLM,介面/呼叫端不變)。
abstract final class CommandInterpreter {
  static const _aliases = <String, BeekoCommand>{
    'today': BeekoCommand.today,
    '今天': BeekoCommand.today,
    'tasks': BeekoCommand.tasks,
    'all': BeekoCommand.tasks,
    '待辦': BeekoCommand.tasks,
    'inbox': BeekoCommand.inbox,
    '待整理': BeekoCommand.inbox,
    'review': BeekoCommand.review,
    '回顧': BeekoCommand.review,
    'reminders': BeekoCommand.reminders,
    '提醒': BeekoCommand.reminders,
    'settings': BeekoCommand.settings,
    '設定': BeekoCommand.settings,
  };

  /// 解析 `/xxx`;非指令或不認得回 null。
  static BeekoCommand? parse(String text) {
    final t = text.trim();
    if (!t.startsWith('/')) return null;
    return _aliases[t.substring(1).toLowerCase()];
  }

  static BeekoCommand? fromKey(String key) =>
      BeekoCommand.values.where((c) => c.key == key).firstOrNull;
}
