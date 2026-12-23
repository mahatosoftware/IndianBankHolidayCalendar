import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Indian Bank Holiday Calendar'**
  String get appTitle;

  /// No description provided for @planYourDaysBetter.
  ///
  /// In en, this message translates to:
  /// **'Plan your days better'**
  String get planYourDaysBetter;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @personalizeExperience.
  ///
  /// In en, this message translates to:
  /// **'Let\'s personalize your experience!'**
  String get personalizeExperience;

  /// No description provided for @areYouABanker.
  ///
  /// In en, this message translates to:
  /// **'Are you a banker?'**
  String get areYouABanker;

  /// No description provided for @iAmABanker.
  ///
  /// In en, this message translates to:
  /// **'I am a Banker'**
  String get iAmABanker;

  /// No description provided for @iAmABankerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get advanced leave insights & holiday combos'**
  String get iAmABankerSubtitle;

  /// No description provided for @iAmNotABanker.
  ///
  /// In en, this message translates to:
  /// **'I am not a Banker'**
  String get iAmNotABanker;

  /// No description provided for @iAmNotABankerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View standard holiday calendar'**
  String get iAmNotABankerSubtitle;

  /// No description provided for @bankerHolidayOptimizer.
  ///
  /// In en, this message translates to:
  /// **'Banker Holiday Optimizer'**
  String get bankerHolidayOptimizer;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset Filters'**
  String get resetFilters;

  /// No description provided for @searchHolidaysHint.
  ///
  /// In en, this message translates to:
  /// **'Search holidays by name, state, or region...'**
  String get searchHolidaysHint;

  /// No description provided for @calendarView.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarView;

  /// No description provided for @upcomingView.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcomingView;

  /// No description provided for @selectDayToView.
  ///
  /// In en, this message translates to:
  /// **'Select a day to view holidays'**
  String get selectDayToView;

  /// No description provided for @noHolidaysOnDay.
  ///
  /// In en, this message translates to:
  /// **'No bank holidays on this day'**
  String get noHolidaysOnDay;

  /// No description provided for @noHolidaysFound.
  ///
  /// In en, this message translates to:
  /// **'No holidays match your filters'**
  String get noHolidaysFound;

  /// No description provided for @bankOpenToday.
  ///
  /// In en, this message translates to:
  /// **'Banks are OPEN today'**
  String get bankOpenToday;

  /// No description provided for @bankClosedToday.
  ///
  /// In en, this message translates to:
  /// **'Banks are CLOSED today'**
  String get bankClosedToday;

  /// No description provided for @closedSunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday (Weekly Off)'**
  String get closedSunday;

  /// No description provided for @closedSecondFourthSat.
  ///
  /// In en, this message translates to:
  /// **'{ordinal} Saturday (Bank Holiday)'**
  String closedSecondFourthSat(String ordinal);

  /// No description provided for @closedFiveDaySat.
  ///
  /// In en, this message translates to:
  /// **'Saturday (5-Day Banking Off)'**
  String get closedFiveDaySat;

  /// No description provided for @openWorkingSaturday.
  ///
  /// In en, this message translates to:
  /// **'{ordinal} Saturday (Working Day)'**
  String openWorkingSaturday(String ordinal);

  /// No description provided for @openRegularWorkingDay.
  ///
  /// In en, this message translates to:
  /// **'Regular working day'**
  String get openRegularWorkingDay;

  /// No description provided for @selectStateForAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Tip: Select your state for accurate local status'**
  String get selectStateForAccuracy;

  /// No description provided for @legendHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get legendHoliday;

  /// No description provided for @legendSatOff.
  ///
  /// In en, this message translates to:
  /// **'2nd/4th Sat'**
  String get legendSatOff;

  /// No description provided for @legendSunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get legendSunday;

  /// No description provided for @leaveOptimizerInsights.
  ///
  /// In en, this message translates to:
  /// **'Leave Optimizer Insights'**
  String get leaveOptimizerInsights;

  /// No description provided for @desiredLeaveDays.
  ///
  /// In en, this message translates to:
  /// **'Desired Leave Days:'**
  String get desiredLeaveDays;

  /// No description provided for @fiveDayBankingMode.
  ///
  /// In en, this message translates to:
  /// **'5-Day Banking Week (All Saturdays Off)'**
  String get fiveDayBankingMode;

  /// No description provided for @yearRoundView.
  ///
  /// In en, this message translates to:
  /// **'Show Best Long Weekends Across Full Year'**
  String get yearRoundView;

  /// No description provided for @topSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Top Suggestions for longest contiguous break:'**
  String get topSuggestions;

  /// No description provided for @noStreaksFound.
  ///
  /// In en, this message translates to:
  /// **'No meaningful consecutive streaks found for {days} leave day(s).'**
  String noStreaksFound(int days);

  /// No description provided for @daysOff.
  ///
  /// In en, this message translates to:
  /// **'{count} Days Off'**
  String daysOff(int count);

  /// No description provided for @takeLeavesOn.
  ///
  /// In en, this message translates to:
  /// **'Take leaves on: {dates}'**
  String takeLeavesOn(String dates);

  /// No description provided for @includesHolidays.
  ///
  /// In en, this message translates to:
  /// **'Includes: {names}'**
  String includesHolidays(String names);

  /// No description provided for @sharePlan.
  ///
  /// In en, this message translates to:
  /// **'Share Plan'**
  String get sharePlan;

  /// No description provided for @exportCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to Calendar'**
  String get exportCalendar;

  /// No description provided for @remindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind Me'**
  String get remindMe;

  /// No description provided for @reminderSet.
  ///
  /// In en, this message translates to:
  /// **'Reminder scheduled for {title}'**
  String reminderSet(String title);

  /// No description provided for @reminderPastDate.
  ///
  /// In en, this message translates to:
  /// **'Cannot set reminder for a past date'**
  String get reminderPastDate;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get hindi;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
