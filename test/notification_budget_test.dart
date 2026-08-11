import 'package:flutter_test/flutter_test.dart';

import 'package:today_app/features/notifications/domain/notification_budget.dart';
import 'package:today_app/features/notifications/domain/notification_models.dart';
import 'package:today_app/features/notifications/domain/notification_preferences.dart';

void main() {
  final now = DateTime(2026, 8, 11, 8, 0);

  NotificationCandidate candidate(
    NotificationCategory category,
    DateTime at,
  ) {
    return NotificationCandidate(
      category: category,
      title: category.name,
      body: 'body',
      scheduledAt: at,
    );
  }

  test('caps at 3 and prefers higher priority', () {
    final prefs = const NotificationPreferences(dailyCap: 3);
    final selected = selectDailyNotifications(
      preferences: prefs,
      now: now,
      candidates: [
        candidate(NotificationCategory.missionNudge, now.add(const Duration(hours: 4))),
        candidate(NotificationCategory.morningBrief, now.add(const Duration(minutes: 30))),
        candidate(NotificationCategory.eveningReflection, now.add(const Duration(hours: 12))),
        // Extra competing "brief" later should be dropped (one per category + already have brief).
        candidate(NotificationCategory.morningBrief, now.add(const Duration(hours: 1))),
      ],
    );

    expect(selected, hasLength(3));
    expect(selected.first.category, NotificationCategory.morningBrief);
    expect(
      selected.map((c) => c.category).toSet(),
      {
        NotificationCategory.morningBrief,
        NotificationCategory.eveningReflection,
        NotificationCategory.missionNudge,
      },
    );
  });

  test('respects quiet hours', () {
    final prefs = const NotificationPreferences(
      quietStartHour: 22,
      quietEndHour: 7,
    );
    final selected = selectDailyNotifications(
      preferences: prefs,
      now: DateTime(2026, 8, 11, 6, 0),
      candidates: [
        candidate(NotificationCategory.morningBrief, DateTime(2026, 8, 11, 6, 30)),
        candidate(NotificationCategory.missionNudge, DateTime(2026, 8, 11, 12)),
      ],
    );

    expect(selected, hasLength(1));
    expect(selected.single.category, NotificationCategory.missionNudge);
  });

  test('skips disabled categories', () {
    final prefs = const NotificationPreferences(
      morningBrief: false,
      missionNudge: true,
      eveningReflection: false,
    );
    final selected = selectDailyNotifications(
      preferences: prefs,
      now: now,
      candidates: buildDefaultCandidates(preferences: prefs, now: now),
    );

    expect(selected, hasLength(1));
    expect(selected.single.category, NotificationCategory.missionNudge);
  });

  test('nextOccurrence rolls to tomorrow when time passed', () {
    final from = DateTime(2026, 8, 11, 8);
    final next = nextOccurrence(from, 7, 30);
    expect(next.day, 12);
    expect(next.hour, 7);
    expect(next.minute, 30);
  });
}
