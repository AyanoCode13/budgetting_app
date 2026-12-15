import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/settings/settings_repository.dart';
import '../../../di/providers.dart';
import '../../../domain/money_format.dart';
import '../../../domain/supported_locales.dart';
import '../../../l10n/app_localizations.dart';

class SettingsUiState {
  const SettingsUiState({
    required this.languageCode,
    required this.currencyCode,
    this.themeMode = ThemeMode.system,
    this.budgetRolloverUsesActuals = true,
  });

  /// `null` = follow system language.
  final String? languageCode;
  final String currencyCode;
  final ThemeMode themeMode;

  /// Category envelope rollover from logged spend (true) or plan (false).
  final bool budgetRolloverUsesActuals;

  Locale get resolvedLocale {
    if (languageCode != null) {
      return Locale(languageCode!);
    }
    final system = ui.PlatformDispatcher.instance.locale;
    final supported = supportedAppLocales
        .any((locale) => locale.languageCode == system.languageCode);
    if (supported) return Locale(system.languageCode);
    return const Locale('en');
  }

  /// Override for [MaterialApp.locale]; null means system.
  Locale? get materialLocale =>
      languageCode == null ? null : Locale(languageCode!);

  String get localeName => resolvedLocale.toLanguageTag();

  String money(double amount) => formatMoney(
        amount,
        currencyCode: currencyCode,
        locale: localeName,
      );

  SettingsUiState copyWith({
    String? languageCode,
    bool clearLanguage = false,
    String? currencyCode,
    ThemeMode? themeMode,
    bool? budgetRolloverUsesActuals,
  }) {
    return SettingsUiState(
      languageCode: clearLanguage ? null : (languageCode ?? this.languageCode),
      currencyCode: currencyCode ?? this.currencyCode,
      themeMode: themeMode ?? this.themeMode,
      budgetRolloverUsesActuals:
          budgetRolloverUsesActuals ?? this.budgetRolloverUsesActuals,
    );
  }
}

final settingsViewModelProvider =
    StateNotifierProvider<SettingsViewModel, SettingsUiState>((ref) {
  return SettingsViewModel(ref.watch(settingsRepositoryProvider));
});

final appLocalizationsProvider = Provider<AppLocalizations>((ref) {
  final settings = ref.watch(settingsViewModelProvider);
  return lookupAppLocalizations(settings.resolvedLocale);
});

class SettingsViewModel extends StateNotifier<SettingsUiState> {
  SettingsViewModel(this._repository)
      : super(
          SettingsUiState(
            languageCode: _repository.readLanguageCode(),
            currencyCode: _repository.readCurrencyCode(),
            themeMode: themeModeFromStorage(_repository.readThemeMode()),
            budgetRolloverUsesActuals:
                _repository.readBudgetRolloverUsesActuals(),
          ),
        );

  final SettingsRepository _repository;

  static ThemeMode themeModeFromStorage(String value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static String themeModeToStorage(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }

  Future<void> setLanguageCode(String? languageCode) async {
    await _repository.saveLanguageCode(languageCode);
    state = state.copyWith(
      languageCode: languageCode,
      clearLanguage: languageCode == null,
    );
  }

  Future<void> setCurrencyCode(String currencyCode) async {
    await _repository.saveCurrencyCode(currencyCode);
    state = state.copyWith(currencyCode: currencyCode);
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    await _repository.saveThemeMode(themeModeToStorage(themeMode));
    state = state.copyWith(themeMode: themeMode);
  }

  Future<void> setBudgetRolloverUsesActuals(bool value) async {
    await _repository.saveBudgetRolloverUsesActuals(value);
    state = state.copyWith(budgetRolloverUsesActuals: value);
  }

  /// Re-read prefs after an external write (e.g. backup restore).
  void reloadFromRepository() {
    state = SettingsUiState(
      languageCode: _repository.readLanguageCode(),
      currencyCode: _repository.readCurrencyCode(),
      themeMode: themeModeFromStorage(_repository.readThemeMode()),
      budgetRolloverUsesActuals: _repository.readBudgetRolloverUsesActuals(),
    );
  }
}
