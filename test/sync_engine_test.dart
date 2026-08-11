import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:today_app/core/database/app_database.dart';
import 'package:today_app/features/sync/domain/sync_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late SyncEngine engine;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    engine = SyncEngine(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('queues changes offline when supabase is not configured', () async {
    await logEntityChange(
      db,
      entityType: 'item',
      entityId: 'abc',
      operation: 'create',
      payload: {'content': 'hello'},
    );

    final result = await engine.syncNow();
    expect(result.status, SyncStatus.queuedOffline);

    final pending = await db.getPendingChanges();
    expect(pending, hasLength(1));
    expect(pending.first.isSynced, isFalse);
  });

  test('marks changes synced when marking manually', () async {
    await logEntityChange(
      db,
      entityType: 'item',
      entityId: 'abc',
      operation: 'create',
      payload: {'content': 'hello'},
    );
    final pending = await db.getPendingChanges();
    await db.markChangesSynced(pending.map((p) => p.id));

    expect(await db.pendingChangeCount(), 0);
  });
}
