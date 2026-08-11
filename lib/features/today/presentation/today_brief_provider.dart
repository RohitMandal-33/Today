import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/calendar_provider.dart';
import '../../../core/providers/database_provider.dart';
import '../../calendar/domain/day_calendar_event.dart';
import '../domain/local_brief_generator.dart';

/// Stable brief stream — regenerates from items + calendar without reload flicker.
final todayBriefProvider = StreamProvider.autoDispose<Brief>((ref) {
  final db = ref.watch(databaseProvider);
  final controller = StreamController<Brief>();

  List<Item>? items;
  var events = <DayCalendarEvent>[];
  var emitting = false;
  Brief? lastBrief;

  Future<void> emit() async {
    if (items == null || emitting || controller.isClosed) return;
    emitting = true;
    try {
      final brief = await refreshLocalBrief(db, calendarEvents: events);
      // Skip identical emits to avoid unnecessary rebuilds.
      if (lastBrief?.narrative == brief.narrative &&
          lastBrief?.missionText == brief.missionText) {
        return;
      }
      lastBrief = brief;
      if (!controller.isClosed) controller.add(brief);
    } finally {
      emitting = false;
    }
  }

  final itemsSub = db.watchAllItems().listen((value) {
    items = value;
    unawaited(emit());
  });

  final calendarSub = ref.listen<AsyncValue<List<DayCalendarEvent>>>(
    todayCalendarEventsProvider,
    (_, next) {
      next.whenData((value) {
        events = value;
        unawaited(emit());
      });
    },
    fireImmediately: true,
  );

  ref.onDispose(() {
    itemsSub.cancel();
    calendarSub.close();
    unawaited(controller.close());
  });

  return controller.stream;
});
