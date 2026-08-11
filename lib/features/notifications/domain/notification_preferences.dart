import 'package:shared_preferences/shared_preferences.dart';

import 'notification_models.dart';

/// User-configurable notification preferences (PRD Ch.21.19).
class NotificationPreferences {
  const NotificationPreferences({
    this.enabled = true,
    this.morningBrief = true,
    this.missionNudge = true,
    this.eveningReflection = true,
    this.quietStartHour = 22,
    this.quietEndHour = 7,
    this.morningHour = 7,
    this.morningMinute = 30,
    this.missionHour = 12,
    this.missionMinute = 0,
    this.reflectionHour = 21,
    this.reflectionMinute = 0,
    this.dailyCap = 3,
  });

  final bool enabled;
  final bool morningBrief;
  final bool missionNudge;
  final bool eveningReflection;
  final int quietStartHour;
  final int quietEndHour;
  final int morningHour;
  final int morningMinute;
  final int missionHour;
  final int missionMinute;
  final int reflectionHour;
  final int reflectionMinute;
  final int dailyCap;

  bool isCategoryEnabled(NotificationCategory category) {
    if (!enabled) return false;
    return switch (category) {
      NotificationCategory.morningBrief => morningBrief,
      NotificationCategory.missionNudge => missionNudge,
      NotificationCategory.eveningReflection => eveningReflection,
    };
  }

  /// Quiet hours wrap overnight by default (22:00–07:00).
  bool isInQuietHours(DateTime time) {
    final hour = time.hour;
    if (quietStartHour == quietEndHour) return false;
    if (quietStartHour < quietEndHour) {
      return hour >= quietStartHour && hour < quietEndHour;
    }
    return hour >= quietStartHour || hour < quietEndHour;
  }

  NotificationPreferences copyWith({
    bool? enabled,
    bool? morningBrief,
    bool? missionNudge,
    bool? eveningReflection,
    int? quietStartHour,
    int? quietEndHour,
    int? morningHour,
    int? morningMinute,
    int? missionHour,
    int? missionMinute,
    int? reflectionHour,
    int? reflectionMinute,
    int? dailyCap,
  }) {
    return NotificationPreferences(
      enabled: enabled ?? this.enabled,
      morningBrief: morningBrief ?? this.morningBrief,
      missionNudge: missionNudge ?? this.missionNudge,
      eveningReflection: eveningReflection ?? this.eveningReflection,
      quietStartHour: quietStartHour ?? this.quietStartHour,
      quietEndHour: quietEndHour ?? this.quietEndHour,
      morningHour: morningHour ?? this.morningHour,
      morningMinute: morningMinute ?? this.morningMinute,
      missionHour: missionHour ?? this.missionHour,
      missionMinute: missionMinute ?? this.missionMinute,
      reflectionHour: reflectionHour ?? this.reflectionHour,
      reflectionMinute: reflectionMinute ?? this.reflectionMinute,
      dailyCap: dailyCap ?? this.dailyCap,
    );
  }

  static Future<NotificationPreferences> load() async {
    final prefs = await SharedPreferences.getInstance();
    return NotificationPreferences(
      enabled: prefs.getBool('notif_enabled') ?? true,
      morningBrief: prefs.getBool('notif_morning') ?? true,
      missionNudge: prefs.getBool('notif_mission') ?? true,
      eveningReflection: prefs.getBool('notif_reflection') ?? true,
      quietStartHour: prefs.getInt('notif_quiet_start') ?? 22,
      quietEndHour: prefs.getInt('notif_quiet_end') ?? 7,
      morningHour: prefs.getInt('notif_morning_hour') ?? 7,
      morningMinute: prefs.getInt('notif_morning_minute') ?? 30,
      missionHour: prefs.getInt('notif_mission_hour') ?? 12,
      missionMinute: prefs.getInt('notif_mission_minute') ?? 0,
      reflectionHour: prefs.getInt('notif_reflection_hour') ?? 21,
      reflectionMinute: prefs.getInt('notif_reflection_minute') ?? 0,
      dailyCap: prefs.getInt('notif_daily_cap') ?? 3,
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_enabled', enabled);
    await prefs.setBool('notif_morning', morningBrief);
    await prefs.setBool('notif_mission', missionNudge);
    await prefs.setBool('notif_reflection', eveningReflection);
    await prefs.setInt('notif_quiet_start', quietStartHour);
    await prefs.setInt('notif_quiet_end', quietEndHour);
    await prefs.setInt('notif_morning_hour', morningHour);
    await prefs.setInt('notif_morning_minute', morningMinute);
    await prefs.setInt('notif_mission_hour', missionHour);
    await prefs.setInt('notif_mission_minute', missionMinute);
    await prefs.setInt('notif_reflection_hour', reflectionHour);
    await prefs.setInt('notif_reflection_minute', reflectionMinute);
    await prefs.setInt('notif_daily_cap', dailyCap);
  }
}
