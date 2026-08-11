import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/item_type.dart';
import '../../calendar/domain/day_calendar_event.dart';

class GeneratedBrief {
  const GeneratedBrief({
    required this.narrative,
    required this.missionText,
  });

  final String narrative;
  final String missionText;
}

/// Offline template brief from today's items + calendar (LLM later — PRD Ch.21.1).
GeneratedBrief generateLocalBrief({
  required DateTime date,
  required List<Item> items,
  List<DayCalendarEvent> calendarEvents = const [],
}) {
  final open = items.where((i) => !i.isCompleted).toList();
  final tasks = open.where((i) => i.type == ItemType.task.storageValue).toList();
  final itemEvents = open.where((i) => i.type == ItemType.event.storageValue).toList();
  final reminders =
      open.where((i) => i.type == ItemType.reminder.storageValue).toList();
  final notes = open.where((i) => i.type == ItemType.note.storageValue).toList();

  if (open.isEmpty && calendarEvents.isEmpty) {
    return const GeneratedBrief(
      narrative:
          "Here's a calm start. Capture one thought when you're ready — "
          "Tomorrow's brief will shape itself around what you add.",
      missionText:
          'Capture one thing that matters today — your brief will personalize from there.',
    );
  }

  final parts = <String>[];
  parts.add("Here's what's shaping up today.");

  if (calendarEvents.isNotEmpty) {
    final first = calendarEvents.first;
    final timeLabel = first.allDay ? 'all day' : _formatTime(first.startAt);
    parts.add(
      calendarEvents.length == 1
          ? 'Your calendar has "${_short(first.title)}" ($timeLabel).'
          : 'Your calendar has ${calendarEvents.length} events — first up is '
              '"${_short(first.title)}" ($timeLabel).',
    );
  }

  if (itemEvents.isNotEmpty) {
    parts.add(
      itemEvents.length == 1
          ? 'You also captured an event: "${_short(itemEvents.first.content)}".'
          : 'You captured ${itemEvents.length} events of your own.',
    );
  }

  if (tasks.isNotEmpty) {
    parts.add(
      tasks.length == 1
          ? 'One open task stands out: "${_short(tasks.first.content)}".'
          : '${tasks.length} open tasks are waiting — top of the list is "${_short(tasks.first.content)}".',
    );
  }

  if (reminders.isNotEmpty) {
    parts.add(
      reminders.length == 1
          ? 'A reminder is set: "${_short(reminders.first.content)}".'
          : '${reminders.length} reminders are queued.',
    );
  }

  if (notes.isNotEmpty &&
      tasks.isEmpty &&
      itemEvents.isEmpty &&
      calendarEvents.isEmpty) {
    parts.add(
      'You captured ${notes.length == 1 ? 'a note' : '${notes.length} notes'} — '
      'pick one to turn into a next step when you can.',
    );
  }

  final mission = _pickMission(
    tasks: tasks,
    itemEvents: itemEvents,
    calendarEvents: calendarEvents,
    open: open,
  );

  return GeneratedBrief(
    narrative: parts.join(' '),
    missionText: mission,
  );
}

String _pickMission({
  required List<Item> tasks,
  required List<Item> itemEvents,
  required List<DayCalendarEvent> calendarEvents,
  required List<Item> open,
}) {
  if (tasks.isNotEmpty) {
    return 'Focus on: ${_short(tasks.first.content)}';
  }
  if (calendarEvents.isNotEmpty) {
    return 'Show up ready for: ${_short(calendarEvents.first.title)}';
  }
  if (itemEvents.isNotEmpty) {
    return 'Show up ready for: ${_short(itemEvents.first.content)}';
  }
  if (open.isNotEmpty) {
    return 'Make progress on: ${_short(open.first.content)}';
  }
  return 'Capture one thing that matters today.';
}

String _formatTime(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.hour >= 12 ? 'pm' : 'am';
  return '$hour:$minute $period';
}

String _short(String text, {int max = 60}) {
  final trimmed = text.trim();
  if (trimmed.length <= max) return trimmed;
  return '${trimmed.substring(0, max - 1)}…';
}

Future<Brief> refreshLocalBrief(
  AppDatabase db, {
  DateTime? forDate,
  List<DayCalendarEvent> calendarEvents = const [],
}) async {
  final date = forDate ?? DateTime.now();
  final dayStart = DateTime(date.year, date.month, date.day);
  final items = await db.getOpenItemsRelevantToday(dayStart);
  final generated = generateLocalBrief(
    date: dayStart,
    items: items,
    calendarEvents: calendarEvents,
  );

  final existing = await db.getBriefForDate(dayStart);
  final id = existing?.id ?? const Uuid().v4();
  final now = DateTime.now();

  await db.upsertBrief(
    BriefsCompanion.insert(
      id: id,
      date: dayStart,
      narrative: generated.narrative,
      missionText: Value(generated.missionText),
      generatedAt: now,
    ),
  );

  return Brief(
    id: id,
    date: dayStart,
    narrative: generated.narrative,
    missionText: generated.missionText,
    generatedAt: now,
    isSynced: false,
  );
}
