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
  });

  /// `null` = follow system language.
  final String? languageCode;
  final String currencyCode;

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
  }) {
    return SettingsUiState(
      languageCode: clearLanguage ? null : (languageCode ?? this.languageCode),
      currencyCode: currencyCode ?? this.currencyCode,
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
          ),
        );

  final SettingsRepository _repository;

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
}
