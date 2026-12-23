import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:bankholiday/l10n/app_localizations.dart';
import '../../data/models/holiday_item.dart';
import '../../services/calendar_export_service.dart';
import '../../services/reminder_service.dart';

class HolidayCard extends StatelessWidget {
  final HolidayItem holiday;

  const HolidayCard({super.key, required this.holiday});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dateFormat = DateFormat('MMM dd, yyyy');
    final dayFormat = DateFormat('EEEE');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.25),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    holiday.holidayName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    holiday.state,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dateFormat.format(holiday.date),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                Text(
                  dayFormat.format(holiday.date),
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    holiday.region,
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: l10n.remindMe,
                  icon: const Icon(Icons.notifications_active_outlined, size: 20),
                  onPressed: () async {
                    final scheduled =
                        await ReminderService.instance.scheduleHolidayReminder(
                      id: holiday.date.millisecondsSinceEpoch ~/ 1000 +
                          holiday.holidayName.hashCode,
                      title: 'Bank Holiday Reminder: ${holiday.holidayName}',
                      body:
                          '${holiday.state} (${holiday.region}) - ${dateFormat.format(holiday.date)}',
                      date: holiday.date,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          scheduled
                              ? l10n.reminderSet(holiday.holidayName)
                              : l10n.reminderPastDate,
                        ),
                      ),
                    );
                  },
                ),
                IconButton(
                  tooltip: l10n.exportCalendar,
                  icon: const Icon(Icons.event_available_outlined, size: 20),
                  onPressed: () =>
                      CalendarExportService.exportHolidayToCalendar(holiday),
                ),
                IconButton(
                  tooltip: l10n.share,
                  icon: const Icon(Icons.share_outlined, size: 20),
                  onPressed: () => CalendarExportService.shareHoliday(holiday),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
