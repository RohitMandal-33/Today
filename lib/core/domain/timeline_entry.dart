import '../database/app_database.dart';

/// Unified Timeline row — Items and Reflections share one chronological stream (PRD Ch.14).
sealed class TimelineEntry {
  DateTime get createdAt;
}

class ItemTimelineEntry extends TimelineEntry {
  ItemTimelineEntry(this.item);

  final Item item;

  @override
  DateTime get createdAt => item.createdAt;
}

class ReflectionTimelineEntry extends TimelineEntry {
  ReflectionTimelineEntry(this.reflection);

  final ReflectionEntry reflection;

  @override
  DateTime get createdAt => reflection.createdAt;
}
