/// XP event types for the idempotent ledger (PRD Ch.21.14).
abstract final class XpEventType {
  static const capture = 'capture';
  static const taskComplete = 'task_complete';
  static const reflection = 'reflection';
}

/// Result of awarding XP — used for level-up feedback.
class XpAwardResult {
  const XpAwardResult({
    required this.xpGained,
    required this.totalXp,
    required this.level,
    required this.leveledUp,
    required this.mood,
  });

  final int xpGained;
  final int totalXp;
  final int level;
  final bool leveledUp;
  final String mood;
}

/// Level curve — early levels are quick, later levels slower (PRD Ch.21.14).
abstract final class LevelCurve {
  static int xpRequiredForLevel(int level) {
    if (level <= 1) return 0;
    return 40 + (level - 2) * 25;
  }

  static int levelForTotalXp(int totalXp) {
    var level = 1;
    var accumulated = 0;
    while (true) {
      final nextThreshold = xpRequiredForLevel(level + 1);
      if (nextThreshold == 0 || accumulated + nextThreshold > totalXp) break;
      accumulated += nextThreshold;
      level++;
    }
    return level;
  }

  static int xpProgressInLevel(int totalXp) {
    var level = 1;
    var accumulated = 0;
    while (true) {
      final nextThreshold = xpRequiredForLevel(level + 1);
      if (nextThreshold == 0 || accumulated + nextThreshold > totalXp) {
        return totalXp - accumulated;
      }
      accumulated += nextThreshold;
      level++;
    }
  }

  static int xpNeededForNextLevel(int totalXp) {
    final level = levelForTotalXp(totalXp);
    return xpRequiredForLevel(level + 1);
  }
}
