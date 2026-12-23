import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../data/models/holiday_item.dart';
import '../utils/leave_optimizer.dart';

/// Exports holidays or leave plans as .ics calendar files and shares text summaries.
class CalendarExportService {
  static String _formatIcsDate(DateTime date) {
    return DateFormat('yyyyMMdd').format(date);
  }

  static String _escapeIcs(String value) {
    return value
        .replaceAll('\\', '\\\\')
        .replaceAll(',', '\\,')
        .replaceAll(';', '\\;')
        .replaceAll('\n', '\\n');
  }

  static Future<void> exportHolidayToCalendar(HolidayItem holiday) async {
    final start = _formatIcsDate(holiday.date);
    final end = _formatIcsDate(holiday.date.add(const Duration(days: 1)));
    final uid = '${start}_${holiday.holidayName.hashCode}@bankholiday.in';
    final nowStamp = DateFormat("yyyyMMdd'T'HHmmss'Z'").format(DateTime.now().toUtc());

    final ics = [
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//Indian Bank Holiday Calendar//EN',
      'BEGIN:VEVENT',
      'UID:$uid',
      'DTSTAMP:$nowStamp',
      'DTSTART;VALUE=DATE:$start',
      'DTEND;VALUE=DATE:$end',
      'SUMMARY:${_escapeIcs('Bank Holiday: ${holiday.holidayName}')}',
      'LOCATION:${_escapeIcs('${holiday.region}, ${holiday.state}')}',
      'DESCRIPTION:${_escapeIcs('Indian Bank Holiday in ${holiday.state} (${holiday.region})')}',
      'END:VEVENT',
      'END:VCALENDAR',
    ].join('\r\n');

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/bank_holiday_$start.ics');
    await file.writeAsString(ics);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/calendar')],
        subject: 'Bank Holiday: ${holiday.holidayName}',
      ),
    );
  }

  static Future<void> shareHoliday(HolidayItem holiday) async {
    final dateStr = DateFormat('EEE, MMM d, yyyy').format(holiday.date);
    final text =
        'Bank Holiday: ${holiday.holidayName}\nDate: $dateStr\nLocation: ${holiday.region}, ${holiday.state}';
    await SharePlus.instance.share(ShareParams(text: text));
  }

  static Future<void> exportLeaveSuggestionToCalendar(
    LeaveSuggestion suggestion,
  ) async {
    final start = _formatIcsDate(suggestion.startDate);
    final end = _formatIcsDate(suggestion.endDate.add(const Duration(days: 1)));
    final uid = 'leave_${start}_$end@bankholiday.in';
    final nowStamp = DateFormat("yyyyMMdd'T'HHmmss'Z'").format(DateTime.now().toUtc());
    final leaveDates = suggestion.requiredLeaveDays
        .map((d) => DateFormat('MMM d').format(d))
        .join(', ');
    final holidays =
        suggestion.includedHolidays.map((h) => h.holidayName).toSet().join(', ');

    final ics = [
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//Indian Bank Holiday Calendar//EN',
      'BEGIN:VEVENT',
      'UID:$uid',
      'DTSTAMP:$nowStamp',
      'DTSTART;VALUE=DATE:$start',
      'DTEND;VALUE=DATE:$end',
      'SUMMARY:${_escapeIcs('${suggestion.totalDaysOff}-Day Break (Bank Leave Plan)')}',
      'DESCRIPTION:${_escapeIcs('Take leave on: $leaveDates${holidays.isNotEmpty ? ' | Includes: $holidays' : ''}')}',
      'END:VEVENT',
      'END:VCALENDAR',
    ].join('\r\n');

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/leave_plan_$start.ics');
    await file.writeAsString(ics);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/calendar')],
        subject: '${suggestion.totalDaysOff}-Day Break Leave Plan',
      ),
    );
  }

  static Future<void> shareLeaveSuggestion(LeaveSuggestion suggestion) async {
    final rangeFormat = DateFormat('MMM d, yyyy');
    final shortFormat = DateFormat('MMM d');
    final leaveDates =
        suggestion.requiredLeaveDays.map((d) => shortFormat.format(d)).join(', ');
    final holidays =
        suggestion.includedHolidays.map((h) => h.holidayName).toSet().join(', ');

    final buffer = StringBuffer()
      ..writeln('${suggestion.totalDaysOff} Days Off!')
      ..writeln(
          'Dates: ${rangeFormat.format(suggestion.startDate)} - ${rangeFormat.format(suggestion.endDate)}')
      ..writeln('Take leave on: $leaveDates');
    if (holidays.isNotEmpty) {
      buffer.writeln('Includes: $holidays');
    }

    await SharePlus.instance.share(ShareParams(text: buffer.toString().trim()));
  }
}
