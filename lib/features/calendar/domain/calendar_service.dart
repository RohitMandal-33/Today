import 'package:device_calendar/device_calendar.dart';
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/database/app_database.dart';
import 'day_calendar_event.dart';

/// Reads Apple/Google calendars via the device calendar APIs (PRD Ch.21.8).
class CalendarService {
  CalendarService(this._db, {DeviceCalendarPlugin? plugin})
      : _plugin = plugin ?? DeviceCalendarPlugin();

  final AppDatabase _db;
  final DeviceCalendarPlugin _plugin;

  static const _prefsConnectedKey = 'calendar_connected';

  Future<bool> isConnected() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefsConnectedKey) ?? false;
  }

  Future<void> _setConnected(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsConnectedKey, value);
  }

  Future<bool> hasPermission() async {
    final result = await _plugin.hasPermissions();
    return result.isSuccess && (result.data ?? false);
  }

  /// Request permission and mark calendar as connected on success.
  Future<CalendarConnectResult> connect() async {
    final permission = await _plugin.requestPermissions();
    if (!permission.isSuccess || !(permission.data ?? false)) {
      await _setConnected(false);
      return CalendarConnectResult.denied;
    }

    await _setConnected(true);
    try {
      await syncWindow();
      return CalendarConnectResult.connected;
    } catch (_) {
      // Permission ok but sync failed — still connected; Brief degrades gracefully.
      return CalendarConnectResult.connected;
    }
  }

  Future<void> disconnect() async {
    await _setConnected(false);
    await _db.clearCachedCalendarEvents();
  }

  /// Pull events for -7 to +30 days into local Drift cache.
  Future<int> syncWindow({DateTime? around}) async {
    final connected = await isConnected();
    if (!connected) return 0;

    final hasPerm = await hasPermission();
    if (!hasPerm) {
      await _setConnected(false);
      return 0;
    }

    final calendarsResult = await _plugin.retrieveCalendars();
    if (!calendarsResult.isSuccess || calendarsResult.data == null) {
      return 0;
    }

    final now = around ?? DateTime.now();
    final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 7));
    final end = DateTime(now.year, now.month, now.day).add(const Duration(days: 31));
    final syncedAt = DateTime.now();
    final cached = <CachedCalendarEventsCompanion>[];

    for (final calendar in calendarsResult.data!) {
      final calendarId = calendar.id;
      if (calendarId == null) continue;

      final eventsResult = await _plugin.retrieveEvents(
        calendarId,
        RetrieveEventsParams(startDate: start, endDate: end),
      );
      if (!eventsResult.isSuccess || eventsResult.data == null) continue;

      for (final event in eventsResult.data!) {
        final eventId = event.eventId;
        final title = event.title?.trim();
        final startRaw = event.start;
        final endRaw = event.end;
        if (eventId == null || title == null || title.isEmpty || startRaw == null || endRaw == null) {
          continue;
        }

        cached.add(
          CachedCalendarEventsCompanion.insert(
            id: '${calendarId}_$eventId',
            calendarId: calendarId,
            calendarName: Value(calendar.name),
            title: title,
            startAt: _toLocal(startRaw),
            endAt: _toLocal(endRaw),
            allDay: Value(event.allDay ?? false),
            location: Value(event.location),
            syncedAt: syncedAt,
          ),
        );
      }
    }

    await _db.replaceCachedCalendarEvents(cached);
    return cached.length;
  }

  Future<List<DayCalendarEvent>> getEventsForDay(DateTime date) async {
    final rows = await _db.getCachedCalendarEventsForDay(date);
    return rows
        .map(
          (row) => DayCalendarEvent(
            id: row.id,
            title: row.title,
            startAt: row.startAt,
            endAt: row.endAt,
            allDay: row.allDay,
            calendarName: row.calendarName,
            location: row.location,
          ),
        )
        .toList();
  }

  Stream<List<DayCalendarEvent>> watchEventsForDay(DateTime date) {
    return _db.watchCachedCalendarEventsForDay(date).map(
          (rows) => rows
              .map(
                (row) => DayCalendarEvent(
                  id: row.id,
                  title: row.title,
                  startAt: row.startAt,
                  endAt: row.endAt,
                  allDay: row.allDay,
                  calendarName: row.calendarName,
                  location: row.location,
                ),
              )
              .toList(),
        );
  }

  DateTime _toLocal(tz.TZDateTime value) => value.toLocal();
}

enum CalendarConnectResult { connected, denied }
