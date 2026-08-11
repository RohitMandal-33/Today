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
}
