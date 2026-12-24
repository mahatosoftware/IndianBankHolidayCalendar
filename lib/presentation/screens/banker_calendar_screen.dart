import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:bankholiday/l10n/app_localizations.dart';
import '../../domain/providers.dart';
import '../../services/calendar_export_service.dart';
import '../../utils/bank_status_helper.dart';
import '../../utils/leave_optimizer.dart';
import '../widgets/bank_status_banner.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/holiday_calendar_view.dart';
import '../widgets/language_menu_button.dart';
import '../widgets/native_ad_card.dart';

class BankerCalendarScreen extends ConsumerStatefulWidget {
  const BankerCalendarScreen({super.key});

  @override
  ConsumerState<BankerCalendarScreen> createState() =>
      _BankerCalendarScreenState();
}

class _BankerCalendarScreenState extends ConsumerState<BankerCalendarScreen> {
  int _leaveDaysWanted = 2;
  bool _yearRoundView = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/choice'),
          ),
          title: Text(
            l10n.bankerHolidayOptimizer,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          actions: [
            const LanguageMenuButton(),
            IconButton(
              icon: const Icon(Icons.exit_to_app),
              onPressed: () => SystemNavigator.pop(),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(
                icon: const Icon(Icons.calendar_month_outlined, size: 20),
                text: l10n.calendarView,
              ),
              Tab(
                icon: const Icon(Icons.auto_awesome_outlined, size: 20),
                child: Text(
                  l10n.leaveOptimizerInsights,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          bottom: true,
          child: TabBarView(
            children: [
              SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom + 16.0,
                ),
                child: Column(
                  children: [
                    const BankStatusBanner(isBankerView: true),
                    _buildSearchAndFilters(context, ref, l10n),
                    const HolidayCalendarView(isBankerView: true),
                  ],
                ),
              ),
              SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom + 16.0,
                ),
                child: Column(
                  children: [
                    const BankStatusBanner(isBankerView: true),
                    _buildSearchAndFilters(context, ref, l10n),
                    _buildOptimizerInsights(context, ref, l10n),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const BannerAdWidget(),
      ),
    );
  }

  Widget _buildOptimizerInsights(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final holidaysAsync = ref.watch(holidaysFutureProvider);
    final year = ref.watch(selectedYearProvider);
    final selectedState = ref.watch(selectedStateProvider);
    final selectedRegion = ref.watch(selectedRegionProvider);
    final selectedMonth = ref.watch(selectedMonthProvider);
    final fiveDayBanking = ref.watch(fiveDayBankingProvider);
    final hasLocationFilter = selectedState != null || selectedRegion != null;
    final effectiveYearRound = _yearRoundView || selectedMonth == null;

    return holidaysAsync.when(
      data: (holidays) {
        var filteredHolidays = holidays.toList();
        if (selectedState != null && selectedState != 'All') {
          filteredHolidays =
              filteredHolidays.where((item) => item.state == selectedState).toList();
        }
        if (selectedRegion != null && selectedRegion != 'All') {
          filteredHolidays = filteredHolidays
              .where((item) => item.region == selectedRegion)
              .toList();
        }

        final suggestions = hasLocationFilter
            ? () {
                final optimizer = LeaveOptimizer(
                  holidays:
                      BankStatusHelper.filterForBankerView(filteredHolidays),
                  year: year,
                  fiveDayBanking: fiveDayBanking,
                );
                var result = optimizer.suggestLeaves(_leaveDaysWanted);
                if (!effectiveYearRound) {
                  result = result
                      .where((s) =>
                          s.startDate.month == selectedMonth ||
                          s.endDate.month == selectedMonth)
                      .toList();
                }
                return result;
              }()
            : <LeaveSuggestion>[];

        final maxCount = effectiveYearRound ? 6 : 3;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.leaveOptimizerInsights,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 0,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          l10n.fiveDayBankingMode,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        value: fiveDayBanking,
                        onChanged: (val) => ref
                            .read(fiveDayBankingProvider.notifier)
                            .setEnabled(val),
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          l10n.yearRoundView,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        value: effectiveYearRound,
                        onChanged: selectedMonth == null
                            ? null
                            : (val) {
                                setState(() {
                                  _yearRoundView = val;
                                });
                              },
                      ),
                      const Divider(height: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.desiredLeaveDays,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                '$_leaveDaysWanted',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Slider(
                            value: _leaveDaysWanted.toDouble(),
                            min: 1,
                            max: 10,
                            divisions: 9,
                            label: '$_leaveDaysWanted',
                            onChanged: (val) {
                              setState(() {
                                _leaveDaysWanted = val.round();
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (!hasLocationFilter)
                        Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 20,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.selectStateForAccuracy,
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        )
                      else if (suggestions.isEmpty)
                        Text(
                          l10n.noStreaksFound(_leaveDaysWanted),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        )
                      else ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            l10n.topSuggestions,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w500),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...() {
                          final visibleSuggestions =
                              suggestions.take(maxCount).toList();
                          final widgets = <Widget>[];
                          for (var i = 0; i < visibleSuggestions.length; i++) {
                            widgets.add(
                              _buildSuggestionTile(
                                context,
                                visibleSuggestions[i],
                                l10n,
                              ),
                            );
                            if (i == 1 && visibleSuggestions.length > 2) {
                              widgets.add(
                                const NativeAdCard(
                                  key: ValueKey('optimizer-native-ad'),
                                  margin: EdgeInsets.symmetric(vertical: 8),
                                ),
                              );
                            }
                          }
                          return widgets;
                        }(),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.all(32.0),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, st) => const Center(child: Text('Failed to load leave insights')),
    );
  }

  Widget _buildSuggestionTile(
    BuildContext context,
    LeaveSuggestion suggestion,
    AppLocalizations l10n,
  ) {
    final dateFormat = DateFormat('MMM d');
    final durationFormat = DateFormat('MMM d, yyyy');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n.daysOff(suggestion.totalDaysOff),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              Text(
                '${durationFormat.format(suggestion.startDate)} - ${dateFormat.format(suggestion.endDate)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.takeLeavesOn(
              suggestion.requiredLeaveDays
                  .map((d) => dateFormat.format(d))
                  .join(', '),
            ),
            style: const TextStyle(fontSize: 13),
          ),
          if (suggestion.includedHolidays.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              l10n.includesHolidays(
                suggestion.includedHolidays
                    .map((h) => h.holidayName)
                    .toSet()
                    .join(', '),
              ),
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () =>
                    CalendarExportService.exportLeaveSuggestionToCalendar(
                        suggestion),
                icon: const Icon(Icons.event_available_outlined, size: 18),
                label: Text(l10n.exportCalendar),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () =>
                    CalendarExportService.shareLeaveSuggestion(suggestion),
                icon: const Icon(Icons.share_outlined, size: 18),
                label: Text(l10n.sharePlan),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFiltersGrid(context, ref, l10n),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                ref.read(selectedYearProvider.notifier).resetToDefault();
                ref.read(selectedMonthProvider.notifier).updateState(DateTime.now().month);
                ref.read(selectedStateProvider.notifier).updateState(null);
                ref.read(selectedRegionProvider.notifier).updateState(null);
                ref.read(searchQueryProvider.notifier).updateQuery('');
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l10n.resetFilters),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersGrid(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final yearsAsync = ref.watch(availableYearsProvider);
    final years = yearsAsync.value ?? [DateTime.now().year];

    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    final states = ref.watch(availableStatesProvider);
    final regions = ref.watch(availableRegionsProvider);

    final selectedYear = ref.watch(selectedYearProvider);
    final selectedMonth = ref.watch(selectedMonthProvider);
    final selectedState = ref.watch(selectedStateProvider);
    final selectedRegion = ref.watch(selectedRegionProvider);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildDropdown<int>(
                context: context,
                label: l10n.year,
                value: years.contains(selectedYear) ? selectedYear : years.first,
                items: years.map((y) {
                  return DropdownMenuItem(
                    value: y,
                    child: Text(
                      y.toString(),
                      style: TextStyle(
                        fontWeight: y == selectedYear ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    ref.read(selectedYearProvider.notifier).updateState(val);
                  }
                },
              ),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: _buildDropdown<int?>(
                context: context,
                label: l10n.month,
                value: selectedMonth,
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(
                      l10n.all,
                      style: TextStyle(
                        fontWeight: selectedMonth == null ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                  ...months.asMap().entries.map((entry) {
                    final val = entry.key + 1;
                    return DropdownMenuItem(
                      value: val,
                      child: Text(
                        entry.value,
                        style: TextStyle(
                          fontWeight: selectedMonth == val ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    );
                  }),
                ],
                onChanged: (val) {
                  ref.read(selectedMonthProvider.notifier).updateState(val);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12.0),
        Row(
          children: [
            Expanded(
              child: _buildDropdown<String?>(
                context: context,
                label: l10n.state,
                value: states.contains(selectedState) ? selectedState : null,
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(
                      l10n.all,
                      style: TextStyle(
                        fontWeight: selectedState == null ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                  ...states.map((s) {
                    return DropdownMenuItem(
                      value: s,
                      child: Text(
                        s,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: selectedState == s ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    );
                  }),
                ],
                onChanged: (val) {
                  ref.read(selectedStateProvider.notifier).updateState(val);
                  ref.read(selectedRegionProvider.notifier).updateState(null);
                },
              ),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: _buildDropdown<String?>(
                context: context,
                label: l10n.region,
                value: regions.contains(selectedRegion) ? selectedRegion : null,
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(
                      l10n.all,
                      style: TextStyle(
                        fontWeight: selectedRegion == null ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                  ...regions.map((r) {
                    return DropdownMenuItem(
                      value: r,
                      child: Text(
                        r,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: selectedRegion == r ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    );
                  }),
                ],
                onChanged: (val) {
                  ref.read(selectedRegionProvider.notifier).updateState(val);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required BuildContext context,
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      key: ValueKey(value),
      initialValue: value,
      items: items,
      onChanged: onChanged,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 2,
          ),
        ),
      ),
      icon: Icon(Icons.arrow_drop_down, color: Theme.of(context).colorScheme.primary),
      borderRadius: BorderRadius.circular(12),
    );
  }
}
