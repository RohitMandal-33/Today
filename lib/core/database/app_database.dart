import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Items, Briefs, Goals, CompanionStates, SyncChanges])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  // --- Items ---

  Stream<List<Item>> watchAllItems() =>
      (select(items)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();

  Future<List<Item>> getItemsForDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (select(items)
          ..where((t) => t.createdAt.isBiggerOrEqualValue(start))
          ..where((t) => t.createdAt.isSmallerThanValue(end))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<int> insertItem(ItemsCompanion item) => into(items).insert(item);

  Future<bool> updateItem(ItemsCompanion item) => update(items).replace(item);

  // --- Briefs ---

  Future<Brief?> getBriefForDate(DateTime date) {
    final dayStart = DateTime(date.year, date.month, date.day);
    return (select(briefs)..where((t) => t.date.equals(dayStart))).getSingleOrNull();
  }

  Future<int> upsertBrief(BriefsCompanion brief) => into(briefs).insertOnConflictUpdate(brief);

  // --- Companion ---

  Future<CompanionState?> getCompanionState() =>
      (select(companionStates)..limit(1)).getSingleOrNull();

  Future<void> ensureCompanionState() async {
    final existing = await getCompanionState();
    if (existing == null) {
      await into(companionStates).insert(
        CompanionStatesCompanion.insert(updatedAt: DateTime.now()),
      );
    }
  }

  // --- Sync log ---

  Future<int> logChange(SyncChangesCompanion change) => into(syncChanges).insert(change);

  Future<List<SyncChange>> getPendingChanges() =>
      (select(syncChanges)..where((t) => t.isSynced.equals(false))).get();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'today.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
