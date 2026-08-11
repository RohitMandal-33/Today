// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Today';

  @override
  String get tabToday => 'Today';

  @override
  String get tabTimeline => 'Timeline';

  @override
  String get tabJourney => 'Journey';

  @override
  String get tabYou => 'You';

  @override
  String get captureHint => 'What\'s on your mind?';

  @override
  String get captureSave => 'Save';

  @override
  String get morningBriefTitle => 'Morning Brief';

  @override
  String get morningBriefEmpty => 'Here\'s a calm start. Capture your first thought to shape tomorrow\'s brief.';

  @override
  String get todaysMissionTitle => 'Today\'s Mission';

  @override
  String get timelineEmpty => 'Your day will appear here. Tap Capture to add your first item.';

  @override
  String get journeyEmpty => 'Complete missions and reflect daily to see your progress here.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get guestModeBanner => 'You\'re using Today as a guest. Sign in anytime to sync across devices.';

  @override
  String get reflectionTitle => 'Daily Reflection';

  @override
  String get reflectionHint => 'A sentence is enough…';

  @override
  String get reflectionSave => 'Save reflection';

  @override
  String get reflectionSkip => 'Skip for today';

  @override
  String get reflectionPrompt => 'Close your day with one short thought.';

  @override
  String get reflectionDone => 'You reflected today — nice work.';

  @override
  String get reflectionStart => 'Reflect';

  @override
  String get xpLabel => 'XP';

  @override
  String get levelLabel => 'Level';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarConnect => 'Connect';

  @override
  String get calendarDisconnect => 'Disconnect';

  @override
  String get calendarConnectHint => 'Connect your device calendars to shape Morning Brief.';

  @override
  String get calendarConnected => 'Calendar connected';

  @override
  String get calendarDenied => 'Calendar access was not granted. You can try again anytime.';

  @override
  String get calendarEmpty => 'Nothing on your calendar for today.';

  @override
  String get calendarAllDay => 'All day';

  @override
  String get calendarRefresh => 'Refresh calendar';

  @override
  String get syncTitle => 'Cloud Sync';

  @override
  String get syncEnable => 'Enable sync';

  @override
  String get syncDisable => 'Disable';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncEnableHint => 'Enable sync to back up your captures across devices.';

  @override
  String get syncEnabled => 'Cloud sync is on. Changes upload when you\'re online.';

  @override
  String get syncNotConfigured => 'Cloud sync queues locally until Supabase keys are added.';

  @override
  String get syncNoPending => 'No pending changes';

  @override
  String syncPendingCount(int count) {
    return '$count pending change(s)';
  }

  @override
  String get syncLastAt => 'Last synced';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsSubtitle => 'At most 3 gentle nudges a day. Quiet hours 10pm–7am.';

  @override
  String get notificationsEnabled => 'Enable notifications';

  @override
  String get notificationsMorning => 'Morning Brief';

  @override
  String get notificationsMission => 'Mission check-in';

  @override
  String get notificationsReflection => 'Evening reflection';

  @override
  String notificationsQuietHours(String start, String end) {
    return 'Quiet hours: $start–$end';
  }

  @override
  String get notificationsAllow => 'Allow notifications';

  @override
  String get notificationsPermissionGranted => 'Notifications scheduled for today';

  @override
  String get notificationsPermissionDenied => 'Permission not granted — you can enable it in system settings';
}
