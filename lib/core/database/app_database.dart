import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/timeline_entry.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Items,
  Briefs,
  Goals,
  CompanionStates,
  SyncChanges,
  ReflectionEntries,
  XpEvents,
  CachedCalendarEvents,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(reflectionEntries);
            await m.createTable(xpEvents);
          }
          if (from < 3) {
            await m.createTable(cachedCalendarEvents);
          }
        },
      );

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

  Future<List<Item>> getOpenItemsRelevantToday(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (select(items)
          ..where((t) => t.isCompleted.equals(false))
          ..where(
            (t) =>
                t.createdAt.isBiggerOrEqualValue(start) &
                    t.createdAt.isSmallerThanValue(end) |
                t.type.isIn(const ['task', 'reminder', 'event']),
          )
          ..orderBy([
            (t) => OrderingTerm.asc(t.type),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .get();
  }

  Stream<List<Item>> watchOpenItems() => (select(items)
        ..where((t) => t.isCompleted.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
      .watch();

  Future<int> insertItem(ItemsCompanion item) => into(items).insert(item);

  Future<bool> updateItem(Item item) => update(items).replace(item);

  Future<void> setItemCompleted(Item item, {required bool completed}) async {
    await (update(items)..where((t) => t.id.equals(item.id))).write(
      ItemsCompanion(
        isCompleted: Value(completed),
        updatedAt: Value(DateTime.now()),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> setItemType(Item item, String type) async {
    await (update(items)..where((t) => t.id.equals(item.id))).write(
      ItemsCompanion(
        type: Value(type),
        updatedAt: Value(DateTime.now()),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> setItemContent(Item item, String content) async {
    await (update(items)..where((t) => t.id.equals(item.id))).write(
      ItemsCompanion(
        content: Value(content),
        updatedAt: Value(DateTime.now()),
        isSynced: const Value(false),
      ),
    );
  }

  // --- Reflections ---

  Stream<List<ReflectionEntry>> watchAllReflections() => (select(reflectionEntries)
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
      .watch();

  Future<ReflectionEntry?> getReflectionForDate(DateTime date) {
    final dayStart = DateTime(date.year, date.month, date.day);
    return (select(reflectionEntries)..where((t) => t.date.equals(dayStart)))
        .getSingleOrNull();
  }

  Future<int> insertReflection(ReflectionEntriesCompanion entry) =>
      into(reflectionEntries).insert(entry);

  // --- Timeline (merged stream) ---

  Stream<List<TimelineEntry>> watchTimeline() {
    final controller = StreamController<List<TimelineEntry>>();
    List<Item>? latestItems;
    List<ReflectionEntry>? latestReflections;

    void emit() {
      if (latestItems == null || latestReflections == null) return;
      final merged = <TimelineEntry>[
        ...latestItems!.map(ItemTimelineEntry.new),
        ...latestReflections!.map(ReflectionTimelineEntry.new),
      ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      controller.add(merged);
    }

    final itemsSub = watchAllItems().listen((data) {
      latestItems = data;
      emit();
    });
    final reflectionsSub = watchAllReflections().listen((data) {
      latestReflections = data;
      emit();
    });

    controller.onCancel = () async {
      await itemsSub.cancel();
      await reflectionsSub.cancel();
    };

    return controller.stream;
  }

  // --- Briefs ---

  Future<Brief?> getBriefForDate(DateTime date) {
    final dayStart = DateTime(date.year, date.month, date.day);
    return (select(briefs)..where((t) => t.date.equals(dayStart))).getSingleOrNull();
  }

  Future<int> upsertBrief(BriefsCompanion brief) => into(briefs).insertOnConflictUpdate(brief);

  // --- Companion ---

  Future<CompanionState?> getCompanionState() =>
      (select(companionStates)..limit(1)).getSingleOrNull();

  Stream<CompanionState?> watchCompanionState() =>
      (select(companionStates)..limit(1)).watchSingleOrNull();

  Future<void> ensureCompanionState() async {
    final existing = await getCompanionState();
    if (existing == null) {
      await into(companionStates).insert(
        CompanionStatesCompanion.insert(updatedAt: DateTime.now()),
      );
    }
  }

  Future<void> updateCompanionState({
    required int xp,
    required int level,
    required String mood,
  }) async {
    final existing = await getCompanionState();
    if (existing == null) {
      await into(companionStates).insert(
        CompanionStatesCompanion.insert(
          xp: Value(xp),
          level: Value(level),
          mood: Value(mood),
          updatedAt: DateTime.now(),
        ),
      );
      return;
    }

    await (update(companionStates)..where((t) => t.id.equals(existing.id))).write(
      CompanionStatesCompanion(
        xp: Value(xp),
        level: Value(level),
        mood: Value(mood),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  // --- XP ledger ---

  Future<XpEvent?> getXpEvent(String eventType, String sourceId) {
    return (select(xpEvents)
          ..where((t) => t.eventType.equals(eventType))
          ..where((t) => t.sourceId.equals(sourceId)))
        .getSingleOrNull();
  }

  Future<int> insertXpEvent(XpEventsCompanion event) => into(xpEvents).insert(event);

  // --- Calendar cache ---

  Future<void> clearCachedCalendarEvents() => delete(cachedCalendarEvents).go();

  Future<void> replaceCachedCalendarEvents(
    List<CachedCalendarEventsCompanion> events,
  ) async {
    await transaction(() async {
      final existing = await select(cachedCalendarEvents).get();
      final nextIds = events.map((e) => e.id.value).toSet();

      for (final row in existing) {
        if (!nextIds.contains(row.id)) {
          await (delete(cachedCalendarEvents)..where((t) => t.id.equals(row.id))).go();
        }
      }

      for (final event in events) {
        await into(cachedCalendarEvents).insertOnConflictUpdate(event);
      }
    });
  }

  Future<List<CachedCalendarEvent>> getCachedCalendarEventsForDay(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (select(cachedCalendarEvents)
          ..where((t) => t.startAt.isSmallerThanValue(end))
          ..where((t) => t.endAt.isBiggerThanValue(start))
          ..orderBy([(t) => OrderingTerm.asc(t.startAt)]))
        .get();
  }

  Stream<List<CachedCalendarEvent>> watchCachedCalendarEventsForDay(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (select(cachedCalendarEvents)
          ..where((t) => t.startAt.isSmallerThanValue(end))
          ..where((t) => t.endAt.isBiggerThanValue(start))
          ..orderBy([(t) => OrderingTerm.asc(t.startAt)]))
        .watch();
  }

  // --- Sync log ---

  Future<int> logChange(SyncChangesCompanion change) => into(syncChanges).insert(change);

  Future<List<SyncChange>> getPendingChanges() =>
      (select(syncChanges)..where((t) => t.isSynced.equals(false))).get();

  Future<void> markChangesSynced(Iterable<int> ids) async {
    if (ids.isEmpty) return;
    await (update(syncChanges)..where((t) => t.id.isIn(ids))).write(
      const SyncChangesCompanion(isSynced: Value(true)),
    );
  }

  Future<int> pendingChangeCount() async {
    final count = countAll();
    final query = selectOnly(syncChanges)
      ..addColumns([count])
      ..where(syncChanges.isSynced.equals(false));
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  Stream<int> watchPendingChangeCount() {
    final count = countAll();
    final query = selectOnly(syncChanges)
      ..addColumns([count])
      ..where(syncChanges.isSynced.equals(false));
    return query.watchSingle().map((row) => row.read(count) ?? 0);
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'today.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
