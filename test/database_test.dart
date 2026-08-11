import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import 'package:today_app/core/database/app_database.dart';
import 'package:today_app/core/domain/item_type.dart';
import 'package:today_app/features/gamification/domain/gamification_service.dart';
import 'package:today_app/features/gamification/domain/level_curve.dart';
import 'package:today_app/features/today/domain/local_brief_generator.dart';

void main() {
  late AppDatabase db;
  late GamificationService gamification;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    gamification = GamificationService(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('inserts and reads captured items offline', () async {
    const uuid = Uuid();
    final id = uuid.v4();
    final now = DateTime.now();

    await db.insertItem(
      ItemsCompanion.insert(
        id: id,
        content: 'Call mom tomorrow',
        type: Value(ItemType.task.storageValue),
        createdAt: now,
        updatedAt: now,
      ),
    );

    final items = await db.watchAllItems().first;
    expect(items, hasLength(1));
    expect(items.first.content, 'Call mom tomorrow');
    expect(items.first.type, ItemType.task.storageValue);
  });

  test('creates default companion state for guest mode', () async {
    await db.ensureCompanionState();
    final state = await db.getCompanionState();

    expect(state, isNotNull);
    expect(state!.level, 1);
    expect(state.xp, 0);
  });

  test('toggle complete and refresh local brief', () async {
    final now = DateTime.now();
    await db.insertItem(
      ItemsCompanion.insert(
        id: const Uuid().v4(),
        content: 'Ship MVP slice',
        type: Value(ItemType.task.storageValue),
        createdAt: now,
        updatedAt: now,
      ),
    );

    final brief = await refreshLocalBrief(db);
    expect(brief.narrative, contains('open task'));
    expect(brief.missionText, contains('Ship MVP slice'));

    final item = (await db.watchAllItems().first).first;
    await db.setItemCompleted(item, completed: true);

    final after = await refreshLocalBrief(db);
    expect(after.narrative, contains('calm start'));
  });

  test('awards XP idempotently', () async {
    final first = await gamification.onItemCaptured('item-1');
    final second = await gamification.onItemCaptured('item-1');

    expect(first?.xpGained, GamificationService.xpCapture);
    expect(second, isNull);

    final state = await db.getCompanionState();
    expect(state!.xp, GamificationService.xpCapture);
    expect(state.level, LevelCurve.levelForTotalXp(GamificationService.xpCapture));
  });

  test('saves reflection and awards XP', () async {
    final now = DateTime.now();
    final dayStart = DateTime(now.year, now.month, now.day);

    await db.insertReflection(
      ReflectionEntriesCompanion.insert(
        id: 'reflection-1',
        date: dayStart,
        prompt: 'What went well?',
        answer: 'Made progress on the app',
        createdAt: now,
      ),
    );

    final result = await gamification.onReflectionSaved('reflection-1');
    expect(result?.xpGained, GamificationService.xpReflection);

    final timeline = await db.watchTimeline().first;
    expect(timeline, hasLength(1));
  });
}
