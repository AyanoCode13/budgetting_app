import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/supported_currencies.dart';

class SettingsRepository {
  SettingsRepository(this._prefs);

  static const _languageKey = 'settings_language_code';
  static const _currencyKey = 'settings_currency_code';
  static const _themeModeKey = 'settings_theme_mode';
  static const _rolloverUsesActualsKey = 'settings_budget_rollover_uses_actuals';
  static const _systemSentinel = '__system__';

  final SharedPreferences _prefs;

  String? readLanguageCode() {
    final value = _prefs.getString(_languageKey);
    if (value == null || value == _systemSentinel) return null;
    return value;
  }

  Future<void> saveLanguageCode(String? languageCode) {
    return _prefs.setString(
      _languageKey,
      languageCode ?? _systemSentinel,
    );
  }

  String readCurrencyCode() {
    return _prefs.getString(_currencyKey) ?? defaultCurrencyCode;
  }

  Future<void> saveCurrencyCode(String currencyCode) {
    return _prefs.setString(_currencyKey, currencyCode);
  }

  /// `system` | `light` | `dark`. Defaults to system.
  String readThemeMode() {
    return _prefs.getString(_themeModeKey) ?? 'system';
  }

  Future<void> saveThemeMode(String themeMode) {
    return _prefs.setString(_themeModeKey, themeMode);
  }

  /// When true, category budget rollover uses logged actual spend.
  /// Defaults to true (real envelopes).
  bool readBudgetRolloverUsesActuals() {
    return _prefs.getBool(_rolloverUsesActualsKey) ?? true;
  }

  Future<void> saveBudgetRolloverUsesActuals(bool value) {
    return _prefs.setBool(_rolloverUsesActualsKey, value);
  }
}
