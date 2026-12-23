// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Indian Bank Holiday Calendar';

  @override
  String get planYourDaysBetter => 'Plan your days better';

  @override
  String get welcome => 'Welcome';

  @override
  String get personalizeExperience => 'Let\'s personalize your experience!';

  @override
  String get areYouABanker => 'Are you a banker?';

  @override
  String get iAmABanker => 'I am a Banker';

  @override
  String get iAmABankerSubtitle =>
      'Get advanced leave insights & holiday combos';

  @override
  String get iAmNotABanker => 'I am not a Banker';

  @override
  String get iAmNotABankerSubtitle => 'View standard holiday calendar';

  @override
  String get bankerHolidayOptimizer => 'Banker Holiday Optimizer';

  @override
  String get year => 'Year';

  @override
  String get month => 'Month';

  @override
  String get state => 'State';

  @override
  String get region => 'Region';

  @override
  String get all => 'All';

  @override
  String get resetFilters => 'Reset Filters';

  @override
  String get searchHolidaysHint =>
      'Search holidays by name, state, or region...';

  @override
  String get calendarView => 'Calendar';

  @override
  String get upcomingView => 'Upcoming';

  @override
  String get selectDayToView => 'Select a day to view holidays';

  @override
  String get noHolidaysOnDay => 'No bank holidays on this day';

  @override
  String get noHolidaysFound => 'No holidays match your filters';

  @override
  String get bankOpenToday => 'Banks are OPEN today';

  @override
  String get bankClosedToday => 'Banks are CLOSED today';

  @override
  String get closedSunday => 'Sunday (Weekly Off)';

  @override
  String closedSecondFourthSat(String ordinal) {
    return '$ordinal Saturday (Bank Holiday)';
  }

  @override
  String get closedFiveDaySat => 'Saturday (5-Day Banking Off)';

  @override
  String openWorkingSaturday(String ordinal) {
    return '$ordinal Saturday (Working Day)';
  }

  @override
  String get openRegularWorkingDay => 'Regular working day';

  @override
  String get selectStateForAccuracy =>
      'Tip: Select your state for accurate local status';

  @override
  String get legendHoliday => 'Holiday';

  @override
  String get legendSatOff => '2nd/4th Sat';

  @override
  String get legendSunday => 'Sunday';

  @override
  String get leaveOptimizerInsights => 'Leave Optimizer Insights';

  @override
  String get desiredLeaveDays => 'Desired Leave Days:';

  @override
  String get fiveDayBankingMode => '5-Day Banking Week (All Saturdays Off)';

  @override
  String get yearRoundView => 'Show Best Long Weekends Across Full Year';

  @override
  String get topSuggestions => 'Top Suggestions for longest contiguous break:';

  @override
  String noStreaksFound(int days) {
    return 'No meaningful consecutive streaks found for $days leave day(s).';
  }

  @override
  String daysOff(int count) {
    return '$count Days Off';
  }

  @override
  String takeLeavesOn(String dates) {
    return 'Take leaves on: $dates';
  }

  @override
  String includesHolidays(String names) {
    return 'Includes: $names';
  }

  @override
  String get sharePlan => 'Share Plan';

  @override
  String get exportCalendar => 'Add to Calendar';

  @override
  String get remindMe => 'Remind Me';

  @override
  String reminderSet(String title) {
    return 'Reminder scheduled for $title';
  }

  @override
  String get reminderPastDate => 'Cannot set reminder for a past date';

  @override
  String get share => 'Share';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get hindi => 'हिन्दी';
}
