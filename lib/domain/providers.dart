import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/holiday_item.dart';
import '../data/repository/holiday_repository.dart';
import '../services/preferences_service.dart';

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  throw UnimplementedError('preferencesServiceProvider must be overridden in main.dart');
});

final holidayRepositoryProvider = Provider((ref) => HolidayRepository());

final availableYearsProvider = FutureProvider<List<int>>((ref) async {
  try {
    final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final years = assetManifest
        .listAssets()
        .map((key) {
          final match = RegExp(r'assets/(\d{4})\.json').firstMatch(key);
          return match != null ? int.parse(match.group(1)!) : null;
        })
        .whereType<int>()
        .toSet()
        .toList()
      ..sort();
    if (years.isNotEmpty) return years;
  } catch (e) {
    // fallback
  }
  return [DateTime.now().year];
});

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final prefs = ref.watch(preferencesServiceProvider);
    return Locale(prefs.localeCode);
  }

  Future<void> setLocale(String languageCode) async {
    state = Locale(languageCode);
    await ref.read(preferencesServiceProvider).setLocaleCode(languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);

class FiveDayBankingNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(preferencesServiceProvider);
    return prefs.fiveDayBanking;
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    await ref.read(preferencesServiceProvider).setFiveDayBanking(enabled);
  }
}

final fiveDayBankingProvider =
    NotifierProvider<FiveDayBankingNotifier, bool>(FiveDayBankingNotifier.new);

int resolveDefaultYear(List<int> availableYears, {int? preferredYear}) {
  final target = preferredYear ?? DateTime.now().year;
  if (availableYears.isEmpty || availableYears.contains(target)) {
    return target;
  }
  return availableYears.reduce(
    (a, b) => (a - target).abs() <= (b - target).abs() ? a : b,
  );
}

class SelectedYearNotifier extends Notifier<int> {
  @override
  int build() {
    final yearsAsync = ref.watch(availableYearsProvider);
    final years = yearsAsync.value ?? const <int>[];
    return resolveDefaultYear(years);
  }

  void updateState(int val) => state = val;

  void resetToDefault() {
    final years = ref.read(availableYearsProvider).value ?? const <int>[];
    state = resolveDefaultYear(years);
  }
}

final selectedYearProvider =
    NotifierProvider<SelectedYearNotifier, int>(SelectedYearNotifier.new);

class SelectedMonthNotifier extends Notifier<int?> {
  @override
  int? build() => DateTime.now().month;
  void updateState(int? val) => state = val;
}

final selectedMonthProvider =
    NotifierProvider<SelectedMonthNotifier, int?>(SelectedMonthNotifier.new);

final holidaysFutureProvider = FutureProvider<List<HolidayItem>>((ref) async {
  final repo = ref.watch(holidayRepositoryProvider);
  final year = ref.watch(selectedYearProvider);
  return repo.fetchHolidays(year);
});

class SelectedStateNotifier extends Notifier<String?> {
  @override
  String? build() {
    final prefs = ref.watch(preferencesServiceProvider);
    return prefs.selectedState;
  }

  void updateState(String? val) {
    state = val;
    ref.read(preferencesServiceProvider).setSelectedState(val);
  }
}

final selectedStateProvider =
    NotifierProvider<SelectedStateNotifier, String?>(SelectedStateNotifier.new);

class SelectedRegionNotifier extends Notifier<String?> {
  @override
  String? build() {
    final prefs = ref.watch(preferencesServiceProvider);
    return prefs.selectedRegion;
  }

  void updateState(String? val) {
    state = val;
    ref.read(preferencesServiceProvider).setSelectedRegion(val);
  }
}

final selectedRegionProvider =
    NotifierProvider<SelectedRegionNotifier, String?>(SelectedRegionNotifier.new);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void updateQuery(String val) => state = val;
}

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

class UpcomingViewModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void setUpcomingMode(bool isUpcoming) => state = isUpcoming;
}

final upcomingViewModeProvider =
    NotifierProvider<UpcomingViewModeNotifier, bool>(UpcomingViewModeNotifier.new);

List<HolidayItem> _applyCommonFilters(
  List<HolidayItem> holidays, {
  String? stateFilter,
  String? regionFilter,
  String query = '',
}) {
  var list = holidays.toList();

  if (stateFilter != null && stateFilter != 'All') {
    list = list.where((item) => item.state == stateFilter).toList();
  }

  if (regionFilter != null && regionFilter != 'All') {
    list = list.where((item) => item.region == regionFilter).toList();
  }

  final q = query.trim().toLowerCase();
  if (q.isNotEmpty) {
    list = list.where((item) {
      return item.holidayName.toLowerCase().contains(q) ||
          item.state.toLowerCase().contains(q) ||
          item.region.toLowerCase().contains(q);
    }).toList();
  }

  list.sort((a, b) => a.date.compareTo(b.date));
  return list;
}

final filteredHolidaysProvider = Provider<AsyncValue<List<HolidayItem>>>((ref) {
  final holidaysAsyncValue = ref.watch(holidaysFutureProvider);
  final month = ref.watch(selectedMonthProvider);
  final stateFilter = ref.watch(selectedStateProvider);
  final regionFilter = ref.watch(selectedRegionProvider);
  final query = ref.watch(searchQueryProvider);

  return holidaysAsyncValue.whenData((holidays) {
    var list = _applyCommonFilters(
      holidays,
      stateFilter: stateFilter,
      regionFilter: regionFilter,
      query: query,
    );

    if (month != null) {
      list = list.where((item) => item.date.month == month).toList();
    }

    return list;
  });
});

/// Holidays filtered by state/region/search (ignoring month), useful for "Today's Status" and "Upcoming" list.
final stateFilteredHolidaysProvider = Provider<AsyncValue<List<HolidayItem>>>((ref) {
  final holidaysAsyncValue = ref.watch(holidaysFutureProvider);
  final stateFilter = ref.watch(selectedStateProvider);
  final regionFilter = ref.watch(selectedRegionProvider);
  final query = ref.watch(searchQueryProvider);

  return holidaysAsyncValue.whenData((holidays) {
    return _applyCommonFilters(
      holidays,
      stateFilter: stateFilter,
      regionFilter: regionFilter,
      query: query,
    );
  });
});

final upcomingHolidaysProvider = Provider<AsyncValue<List<HolidayItem>>>((ref) {
  final stateFiltered = ref.watch(stateFilteredHolidaysProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  return stateFiltered.whenData((holidays) {
    return holidays
        .where((h) => !DateTime(h.date.year, h.date.month, h.date.day).isBefore(today))
        .toList();
  });
});

final availableStatesProvider = Provider<List<String>>((ref) {
  final holidaysAsyncValue = ref.watch(holidaysFutureProvider);
  return holidaysAsyncValue.maybeWhen(
    data: (holidays) => holidays.map((e) => e.state).toSet().toList()..sort(),
    orElse: () => [],
  );
});

final availableRegionsProvider = Provider<List<String>>((ref) {
  final holidaysAsyncValue = ref.watch(holidaysFutureProvider);
  final selectedState = ref.watch(selectedStateProvider);

  return holidaysAsyncValue.maybeWhen(
    data: (holidays) {
      var filtered = holidays.toList();
      if (selectedState != null && selectedState != 'All') {
        filtered = filtered.where((e) => e.state == selectedState).toList();
      }
      return filtered.map((e) => e.region).toSet().toList()..sort();
    },
    orElse: () => [],
  );
});
