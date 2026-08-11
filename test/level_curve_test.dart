import 'package:flutter_test/flutter_test.dart';

import 'package:today_app/features/gamification/domain/level_curve.dart';

void main() {
  group('LevelCurve', () {
    test('starts at level 1 with 0 XP', () {
      expect(LevelCurve.levelForTotalXp(0), 1);
      expect(LevelCurve.xpProgressInLevel(0), 0);
    });

    test('levels up at 40 XP', () {
      expect(LevelCurve.levelForTotalXp(39), 1);
      expect(LevelCurve.levelForTotalXp(40), 2);
      expect(LevelCurve.xpNeededForNextLevel(40), 65);
    });
  });
}
