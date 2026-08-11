/// Lightweight calendar event used by Brief generation (PRD Ch.21.8).
class DayCalendarEvent {
  const DayCalendarEvent({
    required this.id,
    required this.title,
    required this.startAt,
    required this.endAt,
    this.allDay = false,
    this.calendarName,
    this.location,
  });

  final String id;
  final String title;
  final DateTime startAt;
  final DateTime endAt;
  final bool allDay;
  final String? calendarName;
  final String? location;
}
