import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en')
  ];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get appTitle;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get tabTimeline;

  /// No description provided for @tabJourney.
  ///
  /// In en, this message translates to:
  /// **'Journey'**
  String get tabJourney;

  /// No description provided for @tabYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get tabYou;

  /// No description provided for @captureHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your mind?'**
  String get captureHint;

  /// No description provided for @captureSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get captureSave;

  /// No description provided for @morningBriefTitle.
  ///
  /// In en, this message translates to:
  /// **'Morning Brief'**
  String get morningBriefTitle;

  /// No description provided for @morningBriefEmpty.
  ///
  /// In en, this message translates to:
  /// **'Here\'s a calm start. Capture your first thought to shape tomorrow\'s brief.'**
  String get morningBriefEmpty;

  /// No description provided for @todaysMissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Mission'**
  String get todaysMissionTitle;

  /// No description provided for @timelineEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your day will appear here. Tap Capture to add your first item.'**
  String get timelineEmpty;

  /// No description provided for @journeyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Complete missions and reflect daily to see your progress here.'**
  String get journeyEmpty;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @guestModeBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re using Today as a guest. Sign in anytime to sync across devices.'**
  String get guestModeBanner;

  /// No description provided for @reflectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Reflection'**
  String get reflectionTitle;

  /// No description provided for @reflectionHint.
  ///
  /// In en, this message translates to:
  /// **'A sentence is enough…'**
  String get reflectionHint;

  /// No description provided for @reflectionSave.
  ///
  /// In en, this message translates to:
  /// **'Save reflection'**
  String get reflectionSave;

  /// No description provided for @reflectionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for today'**
  String get reflectionSkip;

  /// No description provided for @reflectionPrompt.
  ///
  /// In en, this message translates to:
  /// **'Close your day with one short thought.'**
  String get reflectionPrompt;

  /// No description provided for @reflectionDone.
  ///
  /// In en, this message translates to:
  /// **'You reflected today — nice work.'**
  String get reflectionDone;

  /// No description provided for @reflectionStart.
  ///
  /// In en, this message translates to:
  /// **'Reflect'**
  String get reflectionStart;

  /// No description provided for @xpLabel.
  ///
  /// In en, this message translates to:
  /// **'XP'**
  String get xpLabel;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get levelLabel;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get calendarConnect;

  /// No description provided for @calendarDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get calendarDisconnect;

  /// No description provided for @calendarConnectHint.
  ///
  /// In en, this message translates to:
  /// **'Connect your device calendars to shape Morning Brief.'**
  String get calendarConnectHint;

  /// No description provided for @calendarConnected.
  ///
  /// In en, this message translates to:
  /// **'Calendar connected'**
  String get calendarConnected;

  /// No description provided for @calendarDenied.
  ///
  /// In en, this message translates to:
  /// **'Calendar access was not granted. You can try again anytime.'**
  String get calendarDenied;

  /// No description provided for @calendarEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing on your calendar for today.'**
  String get calendarEmpty;

  /// No description provided for @calendarAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get calendarAllDay;

  /// No description provided for @calendarRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh calendar'**
  String get calendarRefresh;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync'**
  String get syncTitle;

  /// No description provided for @syncEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable sync'**
  String get syncEnable;

  /// No description provided for @syncDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get syncDisable;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncEnableHint.
  ///
  /// In en, this message translates to:
  /// **'Enable sync to back up your captures across devices.'**
  String get syncEnableHint;

  /// No description provided for @syncEnabled.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync is on. Changes upload when you\'re online.'**
  String get syncEnabled;

  /// No description provided for @syncNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync queues locally until Supabase keys are added.'**
  String get syncNotConfigured;

  /// No description provided for @syncNoPending.
  ///
  /// In en, this message translates to:
  /// **'No pending changes'**
  String get syncNoPending;

  /// No description provided for @syncPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pending change(s)'**
  String syncPendingCount(int count);

  /// No description provided for @syncLastAt.
  ///
  /// In en, this message translates to:
  /// **'Last synced'**
  String get syncLastAt;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'At most 3 gentle nudges a day. Quiet hours 10pm–7am.'**
  String get notificationsSubtitle;

  /// No description provided for @notificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get notificationsEnabled;

  /// No description provided for @notificationsMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning Brief'**
  String get notificationsMorning;

  /// No description provided for @notificationsMission.
  ///
  /// In en, this message translates to:
  /// **'Mission check-in'**
  String get notificationsMission;

  /// No description provided for @notificationsReflection.
  ///
  /// In en, this message translates to:
  /// **'Evening reflection'**
  String get notificationsReflection;

  /// No description provided for @notificationsQuietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours: {start}–{end}'**
  String notificationsQuietHours(String start, String end);

  /// No description provided for @notificationsAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get notificationsAllow;

  /// No description provided for @notificationsPermissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Notifications scheduled for today'**
  String get notificationsPermissionGranted;

  /// No description provided for @notificationsPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission not granted — you can enable it in system settings'**
  String get notificationsPermissionDenied;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
