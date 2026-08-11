import 'package:flutter_test/flutter_test.dart';

import 'package:today_app/core/domain/item_type.dart';
import 'package:today_app/features/calendar/domain/day_calendar_event.dart';
import 'package:today_app/features/today/domain/local_brief_generator.dart';
import 'package:today_app/core/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';

void main() {
  test('brief includes calendar events when present', () {
    final brief = generateLocalBrief(
      date: DateTime(2026, 8, 11),
      items: const [],
      calendarEvents: [
        DayCalendarEvent(
          id: '1',
          title: 'Design review',
          startAt: DateTime(2026, 8, 11, 10),
          endAt: DateTime(2026, 8, 11, 11),
        ),
      ],
    );

    expect(brief.narrative, contains('Design review'));
    expect(brief.missionText, contains('Design review'));
  });

  test('brief prefers tasks for mission over calendar', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final now = DateTime.now();
    await db.insertItem(
      ItemsCompanion.insert(
        id: const Uuid().v4(),
        content: 'Ship calendar slice',
        type: Value(ItemType.task.storageValue),
        createdAt: now,
        updatedAt: now,
      ),
    );

    final items = await db.getOpenItemsRelevantToday(now);
    final brief = generateLocalBrief(
      date: now,
      items: items,
      calendarEvents: [
        DayCalendarEvent(
          id: '1',
          title: 'Standup',
          startAt: now,
          endAt: now.add(const Duration(hours: 1)),
        ),
      ],
    );

    expect(brief.missionText, contains('Ship calendar slice'));
    expect(brief.narrative, contains('Standup'));
  });
}
