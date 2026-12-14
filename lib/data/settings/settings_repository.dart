import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/supported_currencies.dart';

class SettingsRepository {
  SettingsRepository(this._prefs);

  static const _languageKey = 'settings_language_code';
  static const _currencyKey = 'settings_currency_code';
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
}
