import '../data/models/holiday_item.dart';

enum BankDayReason {
  holiday,
  sunday,
  secondOrFourthSaturday,
  fiveDaySaturday,
  workingSaturday,
  regularWorkingDay,
}

class BankDayStatus {
  final bool isOpen;
  final BankDayReason reason;
  final List<HolidayItem> holidays;
  final int? saturdayOrder;

  const BankDayStatus({
    required this.isOpen,
    required this.reason,
    this.holidays = const [],
    this.saturdayOrder,
  });
}

/// Determines whether Indian banks are open or closed on [date].
class BankStatusHelper {
  static int saturdayOrder(DateTime date) => (date.day - 1) ~/ 7 + 1;

  /// March 31 and April 1 are working days for bankers due to annual closing.
  static bool isBankClosingWorkingDay(DateTime date) =>
      (date.month == 3 && date.day == 31) ||
      (date.month == 4 && date.day == 1);

  static List<HolidayItem> filterForBankerView(List<HolidayItem> holidays) =>
      holidays.where((h) => !isBankClosingWorkingDay(h.date)).toList();

  static bool isSecondOrFourthSaturday(DateTime date) {
    if (date.weekday != DateTime.saturday) return false;
    final order = saturdayOrder(date);
    return order == 2 || order == 4;
  }

  static String ordinal(int n) {
    return switch (n) {
      1 => '1st',
      2 => '2nd',
      3 => '3rd',
      _ => '${n}th',
    };
  }

  static BankDayStatus evaluate({
    required DateTime date,
    required List<HolidayItem> holidays,
    bool fiveDayBanking = false,
  }) {
    final matchingHolidays = holidays
        .where(
          (h) =>
              h.date.year == date.year &&
              h.date.month == date.month &&
              h.date.day == date.day,
        )
        .toList();

    if (matchingHolidays.isNotEmpty) {
      return BankDayStatus(
        isOpen: false,
        reason: BankDayReason.holiday,
        holidays: matchingHolidays,
      );
    }

    if (date.weekday == DateTime.sunday) {
      return const BankDayStatus(
        isOpen: false,
        reason: BankDayReason.sunday,
      );
    }

    if (date.weekday == DateTime.saturday) {
      final order = saturdayOrder(date);
      if (fiveDayBanking) {
        return BankDayStatus(
          isOpen: false,
          reason: BankDayReason.fiveDaySaturday,
          saturdayOrder: order,
        );
      }
      if (order == 2 || order == 4) {
        return BankDayStatus(
          isOpen: false,
          reason: BankDayReason.secondOrFourthSaturday,
          saturdayOrder: order,
        );
      }
      return BankDayStatus(
        isOpen: true,
        reason: BankDayReason.workingSaturday,
        saturdayOrder: order,
      );
    }

    return const BankDayStatus(
      isOpen: true,
      reason: BankDayReason.regularWorkingDay,
    );
  }
}
