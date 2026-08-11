import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_config.dart';
import 'core/providers/database_provider.dart';
import 'core/providers/notification_provider.dart';
import 'core/providers/sync_provider.dart';
import 'features/calendar/domain/calendar_service.dart';
import 'features/notifications/domain/pending_notification_action.dart';

Future<void> bootstrap(ProviderContainer container) async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.logConfig();

  final db = container.read(databaseProvider);
  await db.ensureCompanionState();

  // Soft-sync calendars if already connected (PRD Ch.21.8).
  try {
    final calendar = CalendarService(db);
    if (await calendar.isConnected()) {
      await calendar.syncWindow();
    }
  } catch (_) {
    // Calendar sync is optional — never block app start.
  }

  // Soft cloud sync of any pending change-log rows.
  try {
    await container.read(syncEngineProvider).syncNow();
  } catch (_) {}

  // Notification engine — local schedule for the three default moments.
  try {
    final engine = container.read(notificationEngineProvider);
    await engine.initialize(
      onTap: (payload) {
        PendingNotificationAction.payload = payload;
      },
    );
    final launchPayload = await engine.scheduler.consumeLaunchPayload();
    if (launchPayload != null) {
      PendingNotificationAction.payload = launchPayload;
    }
    await engine.reschedule();
  } catch (_) {
    // Notifications are optional — never block app start.
  }
}
