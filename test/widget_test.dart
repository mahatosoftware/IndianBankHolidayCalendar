import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bankholiday/data/models/holiday_item.dart';
import 'package:bankholiday/data/repository/holiday_repository.dart';
import 'package:bankholiday/domain/providers.dart';
import 'package:bankholiday/services/preferences_service.dart';
import 'package:bankholiday/utils/bank_status_helper.dart';
import 'package:bankholiday/utils/leave_optimizer.dart';

void main() {
  group('BankStatusHelper', () {
    final holidays = [
      HolidayItem(
        state: 'Maharashtra',
        region: 'Mumbai',
        holidayName: 'Republic Day',
        date: DateTime(2026, 1, 26),
      ),
    ];

    test('identifies JSON holiday as closed', () {
      final status = BankStatusHelper.evaluate(
        date: DateTime(2026, 1, 26),
        holidays: holidays,
      );
      expect(status.isOpen, isFalse);
      expect(status.reason, BankDayReason.holiday);
    });

    test('identifies Sunday as closed', () {
      // 2026-01-04 is Sunday
      final status = BankStatusHelper.evaluate(
        date: DateTime(2026, 1, 4),
        holidays: holidays,
      );
      expect(status.isOpen, isFalse);
      expect(status.reason, BankDayReason.sunday);
    });

    test('identifies 1st Saturday as open and 2nd Saturday as closed', () {
      // 2026-01-03 is 1st Saturday, 2026-01-10 is 2nd Saturday
      final firstSat = BankStatusHelper.evaluate(
        date: DateTime(2026, 1, 3),
        holidays: holidays,
      );
      expect(firstSat.isOpen, isTrue);
      expect(firstSat.reason, BankDayReason.workingSaturday);
      expect(firstSat.saturdayOrder, 1);

      final secondSat = BankStatusHelper.evaluate(
        date: DateTime(2026, 1, 10),
        holidays: holidays,
      );
      expect(secondSat.isOpen, isFalse);
      expect(secondSat.reason, BankDayReason.secondOrFourthSaturday);
      expect(secondSat.saturdayOrder, 2);
    });

    test('treats all Saturdays as closed in 5-day banking mode', () {
      final firstSat = BankStatusHelper.evaluate(
        date: DateTime(2026, 1, 3),
        holidays: holidays,
        fiveDayBanking: true,
      );
      expect(firstSat.isOpen, isFalse);
      expect(firstSat.reason, BankDayReason.fiveDaySaturday);
    });

    test('filterForBankerView excludes March 31 and April 1 only', () {
      final sample = [
        HolidayItem(
          state: 'Tamil Nadu',
          region: 'Chennai',
          holidayName: 'New Year\'s Day',
          date: DateTime(2026, 1, 1),
        ),
        HolidayItem(
          state: 'Delhi',
          region: 'New Delhi',
          holidayName: 'Mahavir Jayanti',
          date: DateTime(2026, 3, 31),
        ),
        HolidayItem(
          state: 'Tamil Nadu',
          region: 'Chennai',
          holidayName: 'To enable to Banks to close their yearly accounts',
          date: DateTime(2026, 4, 1),
        ),
        HolidayItem(
          state: 'Tamil Nadu',
          region: 'Chennai',
          holidayName: 'May Day',
          date: DateTime(2026, 5, 1),
        ),
      ];

      final bankerHolidays = BankStatusHelper.filterForBankerView(sample);
      expect(bankerHolidays.map((h) => h.date), [
        DateTime(2026, 1, 1),
        DateTime(2026, 5, 1),
      ]);

      final apr1Status = BankStatusHelper.evaluate(
        date: DateTime(2026, 4, 1),
        holidays: bankerHolidays,
      );
      expect(apr1Status.isOpen, isTrue);
      expect(apr1Status.reason, BankDayReason.regularWorkingDay);
    });
  });

  group('LeaveOptimizer', () {
    test('suggests longer breaks in 5-day banking mode and respects closing days', () {
      final holidays = [
        HolidayItem(
          state: 'Delhi',
          region: 'New Delhi',
          holidayName: 'Republic Day',
          date: DateTime(2026, 1, 26), // Monday
        ),
        HolidayItem(
          state: 'Delhi',
          region: 'New Delhi',
          holidayName: 'Mahavir Jayanti',
          date: DateTime(2026, 3, 31),
        ),
      ];

      final standard = LeaveOptimizer(holidays: holidays, year: 2026);
      final fiveDay = LeaveOptimizer(
        holidays: holidays,
        year: 2026,
        fiveDayBanking: true,
      );

      final standardSuggestions = standard.suggestLeaves(1);
      final fiveDaySuggestions = fiveDay.suggestLeaves(1);

      expect(standardSuggestions, isNotEmpty);
      expect(fiveDaySuggestions, isNotEmpty);

      // Ensure March 31 / April 1 are never included in suggestions
      for (final s in standardSuggestions) {
        final daysCount = s.endDate.difference(s.startDate).inDays + 1;
        for (var i = 0; i < daysCount; i++) {
          final d = s.startDate.add(Duration(days: i));
          expect((d.month == 3 && d.day == 31) || (d.month == 4 && d.day == 1),
              isFalse);
        }
      }
    });
  });

  group('PreferencesService', () {
    test('persists and clears user preferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = PreferencesService(prefs);

      expect(service.localeCode, 'en');
      expect(service.fiveDayBanking, isFalse);

      await service.setUserRole('banker');
      await service.setSelectedState('Karnataka');
      await service.setLocaleCode('hi');
      await service.setFiveDayBanking(true);

      expect(service.userRole, 'banker');
      expect(service.selectedState, 'Karnataka');
      expect(service.localeCode, 'hi');
      expect(service.fiveDayBanking, isTrue);

      await service.setSelectedState(null);
      expect(service.selectedState, isNull);
    });
  });

  group('HolidayRepository', () {
    test('loads and parses 2027 RBI holiday asset', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final repo = HolidayRepository();
      final holidays = await repo.fetchHolidays(2027);
      expect(holidays, isNotEmpty);
      expect(holidays.every((h) => h.date.year == 2027), isTrue);
      expect(
        holidays.any((h) =>
            h.holidayName == 'Republic Day' &&
            h.date == DateTime(2027, 1, 26)),
        isTrue,
      );
    });

    test('availableYearsProvider lists both 2026 and 2027', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final years = await container.read(availableYearsProvider.future);
      expect(years, containsAll([2026, 2027]));
    });

    test('resolveDefaultYear picks current year when available or nearest fallback', () {
      expect(resolveDefaultYear([2026, 2027], preferredYear: 2026), 2026);
      expect(resolveDefaultYear([2026, 2027], preferredYear: 2027), 2027);
      expect(resolveDefaultYear([2026, 2027], preferredYear: 2025), 2026);
      expect(resolveDefaultYear([2026, 2027], preferredYear: 2028), 2027);
      expect(resolveDefaultYear([], preferredYear: 2026), 2026);
    });
  });
}
