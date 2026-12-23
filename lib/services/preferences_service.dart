import 'package:shared_preferences/shared_preferences.dart';

/// Persists user preferences such as role, default location, locale, and banking week mode.
class PreferencesService {
  static const _keyRole = 'user_role';
  static const _keyState = 'selected_state';
  static const _keyRegion = 'selected_region';
  static const _keyLocale = 'locale_code';
  static const _keyFiveDayBanking = 'five_day_banking';

  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  String? get userRole => _prefs.getString(_keyRole);
  Future<void> setUserRole(String? role) async {
    if (role == null) {
      await _prefs.remove(_keyRole);
    } else {
      await _prefs.setString(_keyRole, role);
    }
  }

  String? get selectedState => _prefs.getString(_keyState);
  Future<void> setSelectedState(String? state) async {
    if (state == null) {
      await _prefs.remove(_keyState);
    } else {
      await _prefs.setString(_keyState, state);
    }
  }

  String? get selectedRegion => _prefs.getString(_keyRegion);
  Future<void> setSelectedRegion(String? region) async {
    if (region == null) {
      await _prefs.remove(_keyRegion);
    } else {
      await _prefs.setString(_keyRegion, region);
    }
  }

  String get localeCode => _prefs.getString(_keyLocale) ?? 'en';
  Future<void> setLocaleCode(String code) async {
    await _prefs.setString(_keyLocale, code);
  }

  bool get fiveDayBanking => _prefs.getBool(_keyFiveDayBanking) ?? false;
  Future<void> setFiveDayBanking(bool value) async {
    await _prefs.setBool(_keyFiveDayBanking, value);
  }
}
