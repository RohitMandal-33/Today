import 'package:drift/drift.dart';

/// Atomic unit created by Quick Capture (PRD Ch.14).
class Items extends Table {
  TextColumn get id => text()();
  TextColumn get content => text()();
  TextColumn get type => text().withDefault(const Constant('note'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get dueAt => dateTime().nullable()();
  RealColumn get amount => real().nullable()();
  TextColumn get linkedGoalId => text().nullable()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Generated daily brief (PRD Ch.14).
class Briefs extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get narrative => text()();
  TextColumn get missionText => text().nullable()();
  DateTimeColumn get generatedAt => dateTime()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Longer-horizon goals (PRD Ch.14).
class Goals extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get colorHex => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// XP, level, companion mood (PRD Ch.14).
class CompanionStates extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get xp => integer().withDefault(const Constant(0))();
  IntColumn get level => integer().withDefault(const Constant(1))();
  TextColumn get mood => text().withDefault(const Constant('neutral'))();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Append-only sync change log (PRD Ch.21.20).
class SyncChanges extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get operation => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
}

/// Daily reflection entries (PRD Ch.14, 21.13) — shown in Timeline stream.
class ReflectionEntries extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get prompt => text()();
  TextColumn get answer => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Idempotent XP ledger (PRD Ch.21.14) — prevents double-award offline/online.
@TableIndex(name: 'uq_xp_event', columns: {#eventType, #sourceId}, unique: true)
class XpEvents extends Table {
  TextColumn get id => text()();
  TextColumn get eventType => text()();
  TextColumn get sourceId => text()();
  IntColumn get xpAmount => integer()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Local read-through cache of device calendar events (PRD Ch.21.8).
class CachedCalendarEvents extends Table {
  TextColumn get id => text()();
  TextColumn get calendarId => text()();
  TextColumn get calendarName => text().nullable()();
  TextColumn get title => text()();
  DateTimeColumn get startAt => dateTime()();
  DateTimeColumn get endAt => dateTime()();
  BoolColumn get allDay => boolean().withDefault(const Constant(false))();
  TextColumn get location => text().nullable()();
  DateTimeColumn get syncedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
