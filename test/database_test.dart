import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import 'package:today_app/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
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
        createdAt: now,
        updatedAt: now,
      ),
    );

    final items = await db.watchAllItems().first;
    expect(items, hasLength(1));
    expect(items.first.content, 'Call mom tomorrow');
  });

  test('creates default companion state for guest mode', () async {
    await db.ensureCompanionState();
    final state = await db.getCompanionState();

    expect(state, isNotNull);
    expect(state!.level, 1);
    expect(state.xp, 0);
  });
}
