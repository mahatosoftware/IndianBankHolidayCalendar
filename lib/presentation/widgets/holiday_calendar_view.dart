import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:bankholiday/l10n/app_localizations.dart';
import '../../data/models/holiday_item.dart';
import '../../domain/providers.dart';
import '../../utils/bank_status_helper.dart';
import 'holiday_card.dart';
import 'native_ad_card.dart';

class HolidayCalendarView extends ConsumerStatefulWidget {
  final bool isBankerView;

  const HolidayCalendarView({super.key, this.isBankerView = false});

  @override
  ConsumerState<HolidayCalendarView> createState() =>
      _HolidayCalendarViewState();
}

class _HolidayCalendarViewState extends ConsumerState<HolidayCalendarView> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  late final TextEditingController _searchController;
  int _upcomingVisibleCount = 50;
  static const int _upcomingPageSize = 50;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(searchQueryProvider),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fiveDayBanking = ref.watch(fiveDayBankingProvider);
    final isUpcomingMode = ref.watch(upcomingViewModeProvider);
    final searchQuery = ref.watch(searchQueryProvider);

    ref.listen<int?>(selectedMonthProvider, (previous, next) {
      if (next != null && next != _focusedDay.month) {
        setState(() {
          _focusedDay = DateTime(_focusedDay.year, next, 1);
        });
      }
    });

    ref.listen<int>(selectedYearProvider, (previous, next) {
      if (next != _focusedDay.year) {
        setState(() {
          _focusedDay = DateTime(next, _focusedDay.month, 1);
        });
      }
    });

    final holidaysAsync = isUpcomingMode
        ? ref.watch(upcomingHolidaysProvider)
        : ref.watch(filteredHolidaysProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: TextField(
            controller: _searchController,
            onChanged: (val) =>
                ref.read(searchQueryProvider.notifier).updateQuery(val),
            decoration: InputDecoration(
              hintText: l10n.searchHolidaysHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        ref.read(searchQueryProvider.notifier).updateQuery('');
                      },
                    )
                  : null,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment<bool>(
                  value: false,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(l10n.calendarView),
                ),
                ButtonSegment<bool>(
                  value: true,
                  icon: const Icon(Icons.upcoming_outlined),
                  label: Text(l10n.upcomingView),
                ),
              ],
              selected: {isUpcomingMode},
              onSelectionChanged: (selection) {
                ref
                    .read(upcomingViewModeProvider.notifier)
                    .setUpcomingMode(selection.first);
              },
            ),
          ),
        ),
        holidaysAsync.when(
          data: (rawHolidays) {
            final holidays = widget.isBankerView
                ? BankStatusHelper.filterForBankerView(rawHolidays)
                : rawHolidays;
            if (isUpcomingMode) {
              if (holidays.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Center(
                    child: Text(
                      l10n.noHolidaysFound,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }
              final visibleCount = holidays.length < _upcomingVisibleCount
                  ? holidays.length
                  : _upcomingVisibleCount;
              final remaining = holidays.length - visibleCount;

              return Column(
                children: [
                  ListView.builder(
                    padding: const EdgeInsets.only(bottom: 8),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: visibleCount,
                    itemBuilder: (context, index) {
                      final card = HolidayCard(holiday: holidays[index]);
                      final shouldInsertAd = (index == 2 ||
                              (index > 2 && (index - 2) % 8 == 0)) &&
                          index < visibleCount - 1;
                      if (!shouldInsertAd) return card;
                      return Column(
                        children: [
                          card,
                          NativeAdCard(
                            key: ValueKey('upcoming-native-ad-$index'),
                          ),
                        ],
                      );
                    },
                  ),
                  if (remaining > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 24, top: 4),
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _upcomingVisibleCount += _upcomingPageSize;
                          });
                        },
                        child: Text('Show more ($remaining remaining)'),
                      ),
                    )
                  else
                    const SizedBox(height: 16),
                ],
              );
            }

            final Map<DateTime, List<HolidayItem>> groupedHolidays = {};
            for (var holiday in holidays) {
              final normalizedDate = DateTime(
                holiday.date.year,
                holiday.date.month,
                holiday.date.day,
              );
              groupedHolidays.putIfAbsent(normalizedDate, () => []).add(holiday);
            }

            final selectedHolidays = _selectedDay != null
                ? (groupedHolidays[DateTime(
                        _selectedDay!.year,
                        _selectedDay!.month,
                        _selectedDay!.day,
                      )] ??
                    [])
                : <HolidayItem>[];

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: TableCalendar<HolidayItem>(
                    firstDay: DateTime.utc(2020, 10, 16),
                    lastDay: DateTime.utc(2030, 3, 14),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                    rowHeight: 48,
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = selectedDay;
                      });
                      final normalizedDate = DateTime(
                        selectedDay.year,
                        selectedDay.month,
                        selectedDay.day,
                      );
                      final dayHolidays = groupedHolidays[normalizedDate] ?? [];
                      _showHolidayDetailsSheet(
                        context: context,
                        l10n: l10n,
                        day: normalizedDate,
                        holidays: dayHolidays,
                        fiveDayBanking: fiveDayBanking,
                      );
                    },
                    onPageChanged: (focusedDay) {
                      final availableYearsAsync =
                          ref.read(availableYearsProvider);
                      final availableYears =
                          availableYearsAsync.value ?? [DateTime.now().year];
                      final currentYear = ref.read(selectedYearProvider);
                      final currentMonth = ref.read(selectedMonthProvider);

                      var targetDay = focusedDay;

                      if (!availableYears.contains(focusedDay.year)) {
                        if (focusedDay.year > currentYear) {
                          targetDay = DateTime(currentYear, 12, 1);
                        } else if (focusedDay.year < currentYear) {
                          targetDay = DateTime(currentYear, 1, 1);
                        }
                      }

                      if (_focusedDay.year != targetDay.year ||
                          _focusedDay.month != targetDay.month) {
                        setState(() {
                          _focusedDay = targetDay;
                        });
                      }

                      if (currentMonth != targetDay.month ||
                          currentYear != targetDay.year) {
                        Future.microtask(() {
                          if (!mounted) return;
                          if (ref.read(selectedMonthProvider) !=
                              targetDay.month) {
                            ref
                                .read(selectedMonthProvider.notifier)
                                .updateState(targetDay.month);
                          }
                          if (ref.read(selectedYearProvider) !=
                              targetDay.year) {
                            ref
                                .read(selectedYearProvider.notifier)
                                .updateState(targetDay.year);
                          }
                        });
                      }
                    },
                    eventLoader: (day) {
                      final normalizedDate =
                          DateTime(day.year, day.month, day.day);
                      return groupedHolidays[normalizedDate] ?? [];
                    },
                    calendarBuilders: CalendarBuilders(
                      defaultBuilder: (context, day, focusedDay) {
                        final isSun = day.weekday == DateTime.sunday;
                        final isSatOff = day.weekday == DateTime.saturday &&
                            (fiveDayBanking ||
                                BankStatusHelper.isSecondOrFourthSaturday(day));
                        if (!isSun && !isSatOff) return null;

                        final color = isSun
                            ? Colors.deepOrange
                            : Colors.amber.shade800;
                        return Center(
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${day.day}',
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    calendarStyle: CalendarStyle(
                      markerDecoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                      markersMaxCount: 1,
                      holidayDecoration: const BoxDecoration(),
                      holidayTextStyle: const TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                      todayDecoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.blue, width: 2),
                      ),
                      todayTextStyle: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                      selectedDecoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      selectedTextStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      outsideDaysVisible: false,
                    ),
                    holidayPredicate: (day) {
                      final normalizedDate =
                          DateTime(day.year, day.month, day.day);
                      return groupedHolidays.containsKey(normalizedDate);
                    },
                    availableCalendarFormats: const {
                      CalendarFormat.month: 'Month',
                    },
                    headerStyle: HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                      leftChevronIcon: Icon(
                        Icons.chevron_left,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      rightChevronIcon: Icon(
                        Icons.chevron_right,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      titleTextStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _buildLegend(context, l10n),
                const SizedBox(height: 12),
                if (_selectedDay != null && selectedHolidays.isNotEmpty)
                  ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: selectedHolidays.length,
                    itemBuilder: (context, index) {
                      final card = HolidayCard(holiday: selectedHolidays[index]);
                      final shouldInsertAd =
                          index == 2 && selectedHolidays.length > 3;
                      if (!shouldInsertAd) return card;
                      return Column(
                        children: [
                          card,
                          NativeAdCard(
                            key: ValueKey('day-native-ad-$index'),
                          ),
                        ],
                      );
                    },
                  )
                else if (_selectedDay != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    child: Text(
                      _selectedDayStatusText(
                        l10n,
                        _selectedDay!,
                        fiveDayBanking,
                      ),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24, top: 8),
                    child: Center(
                      child: Text(
                        l10n.selectDayToView,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => const Center(child: Text('Error loading data')),
        ),
      ],
    );
  }

  void _showHolidayDetailsSheet({
    required BuildContext context,
    required AppLocalizations l10n,
    required DateTime day,
    required List<HolidayItem> holidays,
    required bool fiveDayBanking,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final status = BankStatusHelper.evaluate(
      date: day,
      holidays: holidays,
      fiveDayBanking: fiveDayBanking,
    );
    final isOpen = status.isOpen;
    final accentColor = isOpen ? Colors.green.shade800 : Colors.red.shade800;
    final statusText = _selectedDayStatusText(l10n, day, fiveDayBanking);
    final dateTitle = DateFormat('EEEE, MMM d, yyyy').format(day);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: holidays.isEmpty ? 0.32 : (holidays.length > 2 ? 0.65 : 0.45),
          minChildSize: 0.25,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dateTitle,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  isOpen
                                      ? Icons.check_circle_rounded
                                      : Icons.cancel_rounded,
                                  color: accentColor,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    holidays.isNotEmpty
                                        ? '${holidays.length} holiday record${holidays.length == 1 ? '' : 's'}'
                                        : statusText,
                                    style: TextStyle(
                                      color: accentColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: holidays.isNotEmpty
                      ? ListView.builder(
                          controller: scrollController,
                          padding: EdgeInsets.only(
                            top: 8,
                            bottom: MediaQuery.of(context).padding.bottom + 16,
                          ),
                          itemCount: holidays.length,
                          itemBuilder: (context, index) {
                            return HolidayCard(holiday: holidays[index]);
                          },
                        )
                      : Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              statusText,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _selectedDayStatusText(
    AppLocalizations l10n,
    DateTime day,
    bool fiveDayBanking,
  ) {
    final status = BankStatusHelper.evaluate(
      date: day,
      holidays: const [],
      fiveDayBanking: fiveDayBanking,
    );
    return switch (status.reason) {
      BankDayReason.sunday => l10n.closedSunday,
      BankDayReason.secondOrFourthSaturday =>
        l10n.closedSecondFourthSat(BankStatusHelper.ordinal(status.saturdayOrder ?? 2)),
      BankDayReason.fiveDaySaturday => l10n.closedFiveDaySat,
      _ => l10n.noHolidaysOnDay,
    };
  }

  Widget _buildLegend(BuildContext context, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 16,
        runSpacing: 6,
        alignment: WrapAlignment.center,
        children: [
          _legendDot(context, Colors.redAccent, l10n.legendHoliday),
          _legendDot(context, Colors.amber.shade800, l10n.legendSatOff),
          _legendDot(context, Colors.deepOrange, l10n.legendSunday),
        ],
      ),
    );
  }

  Widget _legendDot(BuildContext context, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
