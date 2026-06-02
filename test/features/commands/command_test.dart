import 'package:flutter_test/flutter_test.dart';

import 'package:mochi/features/commands/command.dart';

void main() {
  group('CommandInterpreter.parse', () {
    test('英文 slash', () {
      expect(CommandInterpreter.parse('/today'), BeekoCommand.today);
      expect(CommandInterpreter.parse('/tasks'), BeekoCommand.tasks);
      expect(CommandInterpreter.parse('/review'), BeekoCommand.review);
    });

    test('中文 slash', () {
      expect(CommandInterpreter.parse('/今天'), BeekoCommand.today);
      expect(CommandInterpreter.parse('/待辦'), BeekoCommand.tasks);
      expect(CommandInterpreter.parse('/設定'), BeekoCommand.settings);
    });

    test('大小寫 + 前後空白', () {
      expect(CommandInterpreter.parse('  /TODAY '), BeekoCommand.today);
    });

    test('非指令 / 不認得 → null', () {
      expect(CommandInterpreter.parse('今天天氣好'), isNull);
      expect(CommandInterpreter.parse('/nope'), isNull);
    });

    test('fromKey 還原', () {
      expect(CommandInterpreter.fromKey('review'), BeekoCommand.review);
      expect(CommandInterpreter.fromKey('zzz'), isNull);
    });
  });
}
