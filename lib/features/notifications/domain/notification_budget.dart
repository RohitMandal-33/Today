import 'notification_models.dart';
import 'notification_preferences.dart';

/// Budget-aware selection: max N/day, priority order, quiet-hours respect (PRD Ch.21.19).
List<NotificationCandidate> selectDailyNotifications({
  required List<NotificationCandidate> candidates,
  required NotificationPreferences preferences,
  DateTime? now,
}) {
  final clock = now ?? DateTime.now();
  final eligible = candidates.where((candidate) {
    if (!preferences.isCategoryEnabled(candidate.category)) return false;
    if (preferences.isInQuietHours(candidate.scheduledAt)) return false;
    // Don't schedule in the past for today.
    if (candidate.scheduledAt.isBefore(clock)) return false;
    return true;
  }).toList()
    ..sort((a, b) {
      final byPriority = b.category.priority.compareTo(a.category.priority);
      if (byPriority != 0) return byPriority;
      return a.scheduledAt.compareTo(b.scheduledAt);
    });

  // Cap + one-per-category (three default moments).
  final selected = <NotificationCandidate>[];
  final seen = <NotificationCategory>{};
  for (final candidate in eligible) {
    if (seen.contains(candidate.category)) continue;
    selected.add(candidate);
    seen.add(candidate.category);
    if (selected.length >= preferences.dailyCap) break;
  }
  return selected;
}

DateTime nextOccurrence(DateTime from, int hour, int minute) {
  var scheduled = DateTime(from.year, from.month, from.day, hour, minute);
  if (!scheduled.isAfter(from)) {
    scheduled = scheduled.add(const Duration(days: 1));
  }
  return scheduled;
}

List<NotificationCandidate> buildDefaultCandidates({
  required NotificationPreferences preferences,
  required DateTime now,
  String? missionPreview,
}) {
  return [
    NotificationCandidate(
      category: NotificationCategory.morningBrief,
      title: 'Your day is shaping up',
      body: 'Tap to see your Morning Brief',
      scheduledAt: nextOccurrence(now, preferences.morningHour, preferences.morningMinute),
    ),
    NotificationCandidate(
      category: NotificationCategory.missionNudge,
      title: "Today's Mission",
      body: missionPreview == null || missionPreview.isEmpty
          ? 'A gentle check-in on what matters today'
          : missionPreview,
      scheduledAt: nextOccurrence(now, preferences.missionHour, preferences.missionMinute),
    ),
    NotificationCandidate(
      category: NotificationCategory.eveningReflection,
      title: 'Want a 10-second reflection?',
      body: 'One short thought to close the day — optional, no pressure',
      scheduledAt:
          nextOccurrence(now, preferences.reflectionHour, preferences.reflectionMinute),
    ),
  ];
}
