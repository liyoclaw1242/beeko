// 純 Dart 單元測試示範(不需裝置) —— 對應你問的 React `*.spec.ts`。
// 跑法:`flutter test test/features/home/mascot_mood_test.dart`
//      或 `dart test`(整包)。
import 'package:flutter_test/flutter_test.dart';

import 'package:mochi/core/design/theme/app_palette.dart';
import 'package:mochi/features/home/mascot_mood.dart';

void main() {
  group('computeMood', () {
    test('逾期 3 件以上 → anxious', () {
      expect(
        computeMood(completed: 0, created: 5, overdue: 3),
        equals(MascotMood.anxious),
      );
    });

    test('逾期 1-2 件 → nudge', () {
      expect(
        computeMood(completed: 2, created: 5, overdue: 1),
        equals(MascotMood.nudge),
      );
    });

    test('沒逾期、今天沒建任何待辦 → calm', () {
      expect(
        computeMood(completed: 0, created: 0, overdue: 0),
        equals(MascotMood.calm),
      );
    });

    test('沒逾期、完成率 >= 0.6 → happy', () {
      expect(
        computeMood(completed: 3, created: 5, overdue: 0),
        equals(MascotMood.happy),
      );
    });

    test('沒逾期、完成率偏低 → calm', () {
      expect(
        computeMood(completed: 1, created: 5, overdue: 0),
        equals(MascotMood.calm),
      );
    });
  });
}
