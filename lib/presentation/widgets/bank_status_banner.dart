import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankholiday/l10n/app_localizations.dart';
import '../../domain/providers.dart';
import '../../utils/bank_status_helper.dart';

/// Displays whether Indian banks are open or closed today based on selected filters.
class BankStatusBanner extends ConsumerWidget {
  final bool isBankerView;

  const BankStatusBanner({super.key, this.isBankerView = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final selectedState = ref.watch(selectedStateProvider);
    final selectedRegion = ref.watch(selectedRegionProvider);
    final hasStateOrRegionFilter =
        (selectedState != null && selectedState != 'All') ||
        (selectedRegion != null && selectedRegion != 'All');

    if (!hasStateOrRegionFilter) {
      return const SizedBox.shrink();
    }

    final holidaysAsync = ref.watch(stateFilteredHolidaysProvider);
    final fiveDayBanking = ref.watch(fiveDayBankingProvider);

    return holidaysAsync.when(
      data: (holidays) {
        final effectiveHolidays = isBankerView
            ? BankStatusHelper.filterForBankerView(holidays)
            : holidays;
        final now = DateTime.now();
        final status = BankStatusHelper.evaluate(
          date: now,
          holidays: effectiveHolidays,
          fiveDayBanking: fiveDayBanking,
        );

        final isOpen = status.isOpen;
        final colorScheme = Theme.of(context).colorScheme;
        final bgColor = isOpen
            ? Colors.green.withValues(alpha: 0.12)
            : Colors.red.withValues(alpha: 0.12);
        final borderColor = isOpen
            ? Colors.green.withValues(alpha: 0.4)
            : Colors.red.withValues(alpha: 0.4);
        final accentColor = isOpen ? Colors.green.shade800 : Colors.red.shade800;

        final reasonText = switch (status.reason) {
          BankDayReason.holiday => status.holidays.map((h) => h.holidayName).toSet().join(', '),
          BankDayReason.sunday => l10n.closedSunday,
          BankDayReason.secondOrFourthSaturday =>
            l10n.closedSecondFourthSat(BankStatusHelper.ordinal(status.saturdayOrder ?? 2)),
          BankDayReason.fiveDaySaturday => l10n.closedFiveDaySat,
          BankDayReason.workingSaturday =>
            l10n.openWorkingSaturday(BankStatusHelper.ordinal(status.saturdayOrder ?? 1)),
          BankDayReason.regularWorkingDay => l10n.openRegularWorkingDay,
        };

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Icon(
                  isOpen ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: accentColor,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOpen ? l10n.bankOpenToday : l10n.bankClosedToday,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        reasonText,
                        style: TextStyle(
                          fontSize: 13,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      if (selectedState == null) ...[
                        const SizedBox(height: 2),
                        Text(
                          l10n.selectStateForAccuracy,
                          style: TextStyle(
                            fontSize: 11,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}
