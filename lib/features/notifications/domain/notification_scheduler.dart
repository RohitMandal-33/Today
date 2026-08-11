import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'notification_models.dart';

typedef NotificationTapCallback = void Function(String? payload);

/// Thin wrapper around flutter_local_notifications.
class NotificationScheduler {
  NotificationScheduler();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  NotificationTapCallback? onTap;
  var _initialized = false;

  bool get supportsScheduling =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS);

  Future<void> initialize({NotificationTapCallback? onTap}) async {
    this.onTap = onTap;
    if (!supportsScheduling || _initialized) return;

    tz_data.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(android: android, iOS: ios, macOS: ios);

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        this.onTap?.call(response.payload);
      },
    );

    _initialized = true;
  }

  Future<bool> requestPermission() async {
    if (!supportsScheduling) return false;

    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? false;
    }

    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final granted = await ios?.requestPermissions(alert: true, badge: true, sound: true);
    return granted ?? false;
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }

  Future<void> scheduleCandidates(List<NotificationCandidate> candidates) async {
    if (!supportsScheduling || !_initialized) return;

    await cancelAll();

    for (final candidate in candidates) {
      final id = candidate.category.index + 100;
      final when = tz.TZDateTime.from(candidate.scheduledAt, tz.local);

      await _plugin.zonedSchedule(
        id,
        candidate.title,
        candidate.body,
        when,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'today_daily',
            'Daily moments',
            channelDescription: 'Morning Brief, Mission, and Reflection reminders',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            styleInformation: BigTextStyleInformation(candidate.body),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: candidate.category.payload,
      );
    }
  }

  Future<String?> consumeLaunchPayload() async {
    if (!_initialized) return null;
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return null;
    return details!.notificationResponse?.payload;
  }
}
