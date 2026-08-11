import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import 'level_curve.dart';

/// Awards XP idempotently and updates companion state (PRD Ch.21.14).
class GamificationService {
  GamificationService(this._db);

  final AppDatabase _db;

  static const xpCapture = 5;
  static const xpTaskComplete = 10;
  static const xpReflection = 15;

  Future<XpAwardResult?> awardXp({
    required String eventType,
    required String sourceId,
    required int amount,
    required String mood,
  }) async {
    await _db.ensureCompanionState();

    final existing = await _db.getXpEvent(eventType, sourceId);
    if (existing != null) return null;

    final now = DateTime.now();
    await _db.insertXpEvent(
      XpEventsCompanion.insert(
        id: const Uuid().v4(),
        eventType: eventType,
        sourceId: sourceId,
        xpAmount: amount,
        createdAt: now,
      ),
    );

    final state = await _db.getCompanionState();
    final previousLevel = state?.level ?? 1;
    final newXp = (state?.xp ?? 0) + amount;
    final newLevel = LevelCurve.levelForTotalXp(newXp);

    await _db.updateCompanionState(
      xp: newXp,
      level: newLevel,
      mood: mood,
    );

    return XpAwardResult(
      xpGained: amount,
      totalXp: newXp,
      level: newLevel,
      leveledUp: newLevel > previousLevel,
      mood: mood,
    );
  }

  Future<XpAwardResult?> onItemCaptured(String itemId) => awardXp(
        eventType: XpEventType.capture,
        sourceId: itemId,
        amount: xpCapture,
        mood: 'happy',
      );

  Future<XpAwardResult?> onTaskCompleted(String itemId) => awardXp(
        eventType: XpEventType.taskComplete,
        sourceId: itemId,
        amount: xpTaskComplete,
        mood: 'proud',
      );

  Future<XpAwardResult?> onReflectionSaved(String reflectionId) => awardXp(
        eventType: XpEventType.reflection,
        sourceId: reflectionId,
        amount: xpReflection,
        mood: 'proud',
      );
}
