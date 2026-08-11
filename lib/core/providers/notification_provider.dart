import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/notifications/domain/notification_engine.dart';
import '../../features/notifications/domain/notification_preferences.dart';
import '../../features/notifications/domain/notification_scheduler.dart';
import 'database_provider.dart';

final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) {
  return NotificationScheduler();
});

final notificationEngineProvider = Provider<NotificationEngine>((ref) {
  return NotificationEngine(
    ref.watch(databaseProvider),
    ref.watch(notificationSchedulerProvider),
  );
});

final notificationPreferencesProvider =
    FutureProvider.autoDispose<NotificationPreferences>((ref) async {
  return NotificationPreferences.load();
});
