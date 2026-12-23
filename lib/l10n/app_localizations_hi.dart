// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'भारतीय बैंक अवकाश कैलेंडर';

  @override
  String get planYourDaysBetter => 'अपने दिनों की बेहतर योजना बनाएं';

  @override
  String get welcome => 'स्वागत है';

  @override
  String get personalizeExperience => 'आइए अपने अनुभव को व्यक्तिगत बनाएं!';

  @override
  String get areYouABanker => 'क्या आप बैंकर हैं?';

  @override
  String get iAmABanker => 'मैं एक बैंकर हूँ';

  @override
  String get iAmABankerSubtitle =>
      'छुट्टी की स्मार्ट योजना और लॉन्ग वीकेंड देखें';

  @override
  String get iAmNotABanker => 'मैं बैंकर नहीं हूँ';

  @override
  String get iAmNotABankerSubtitle => 'सामान्य बैंक अवकाश कैलेंडर देखें';

  @override
  String get bankerHolidayOptimizer => 'बैंकर अवकाश प्लानर';

  @override
  String get year => 'वर्ष';

  @override
  String get month => 'माह';

  @override
  String get state => 'राज्य';

  @override
  String get region => 'क्षेत्र';

  @override
  String get all => 'सभी';

  @override
  String get resetFilters => 'फ़िल्टर रीसेट करें';

  @override
  String get searchHolidaysHint => 'छुट्टी का नाम, राज्य या क्षेत्र खोजें...';

  @override
  String get calendarView => 'कैलेंडर';

  @override
  String get upcomingView => 'आगामी';

  @override
  String get selectDayToView => 'अवकाश देखने के लिए कोई दिन चुनें';

  @override
  String get noHolidaysOnDay => 'इस दिन कोई बैंक अवकाश नहीं है';

  @override
  String get noHolidaysFound => 'आपके फ़िल्टर से कोई अवकाश नहीं मिला';

  @override
  String get bankOpenToday => 'आज बैंक खुले हैं';

  @override
  String get bankClosedToday => 'आज बैंक बंद हैं';

  @override
  String get closedSunday => 'रविवार (साप्ताहिक अवकाश)';

  @override
  String closedSecondFourthSat(String ordinal) {
    return '$ordinal शनिवार (बैंक अवकाश)';
  }

  @override
  String get closedFiveDaySat => 'शनिवार (5-दिवसीय बैंकिंग अवकाश)';

  @override
  String openWorkingSaturday(String ordinal) {
    return '$ordinal शनिवार (कार्य दिवस)';
  }

  @override
  String get openRegularWorkingDay => 'सामान्य कार्य दिवस';

  @override
  String get selectStateForAccuracy =>
      'सुझाव: सटीक स्थिति के लिए अपना राज्य चुनें';

  @override
  String get legendHoliday => 'अवकाश';

  @override
  String get legendSatOff => 'दूसरा/चौथा शनि';

  @override
  String get legendSunday => 'रविवार';

  @override
  String get leaveOptimizerInsights => 'छुट्टी प्लानर सुझाव';

  @override
  String get desiredLeaveDays => 'इच्छित छुट्टी के दिन:';

  @override
  String get fiveDayBankingMode => '5-दिवसीय बैंकिंग सप्ताह (सभी शनिवार बंद)';

  @override
  String get yearRoundView => 'पूरे वर्ष के सर्वश्रेष्ठ लॉन्ग वीकेंड दिखाएं';

  @override
  String get topSuggestions => 'सबसे लंबे अवकाश के शीर्ष सुझाव:';

  @override
  String noStreaksFound(int days) {
    return '$days छुट्टी के दिन के लिए कोई उपयुक्त लॉन्ग वीकेंड नहीं मिला।';
  }

  @override
  String daysOff(int count) {
    return '$count दिन की छुट्टी';
  }

  @override
  String takeLeavesOn(String dates) {
    return 'छुट्टी लें: $dates';
  }

  @override
  String includesHolidays(String names) {
    return 'शामिल अवकाश: $names';
  }

  @override
  String get sharePlan => 'योजना साझा करें';

  @override
  String get exportCalendar => 'कैलेंडर में जोड़ें';

  @override
  String get remindMe => 'रिमाइंडर सेट करें';

  @override
  String reminderSet(String title) {
    return '$title के लिए रिमाइंडर सेट हो गया';
  }

  @override
  String get reminderPastDate =>
      'बीती हुई तारीख के लिए रिमाइंडर सेट नहीं किया जा सकता';

  @override
  String get share => 'साझा करें';

  @override
  String get language => 'भाषा';

  @override
  String get english => 'English';

  @override
  String get hindi => 'हिन्दी';
}
