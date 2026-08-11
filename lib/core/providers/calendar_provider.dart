import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/calendar/domain/calendar_service.dart';
import '../../features/calendar/domain/day_calendar_event.dart';
import 'database_provider.dart';

final calendarServiceProvider = Provider<CalendarService>((ref) {
  return CalendarService(ref.watch(databaseProvider));
});

final calendarConnectedProvider = FutureProvider.autoDispose<bool>((ref) async {
  return ref.watch(calendarServiceProvider).isConnected();
});

final todayCalendarEventsProvider =
    StreamProvider.autoDispose<List<DayCalendarEvent>>((ref) {
  final service = ref.watch(calendarServiceProvider);
  return service.watchEventsForDay(DateTime.now());
});
