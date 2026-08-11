/// The three default notification moments (PRD Ch.23).
enum NotificationCategory {
  morningBrief,
  missionNudge,
  eveningReflection;

  String get storageKey => name;

  int get priority => switch (this) {
        NotificationCategory.morningBrief => 100,
        NotificationCategory.eveningReflection => 80,
        NotificationCategory.missionNudge => 60,
      };

  String get payload => switch (this) {
        NotificationCategory.morningBrief => 'route:/today/brief',
        NotificationCategory.missionNudge => 'route:/today',
        NotificationCategory.eveningReflection => 'action:reflect',
      };

  static NotificationCategory? fromStorage(String value) {
    for (final category in NotificationCategory.values) {
      if (category.storageKey == value) return category;
    }
    return null;
  }
}

class NotificationCandidate {
  const NotificationCandidate({
    required this.category,
    required this.title,
    required this.body,
    required this.scheduledAt,
  });

  final NotificationCategory category;
  final String title;
  final String body;
  final DateTime scheduledAt;
}
