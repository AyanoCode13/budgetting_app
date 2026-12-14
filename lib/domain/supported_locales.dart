import 'package:flutter/material.dart';

class AppLanguageOption {
  const AppLanguageOption({
    required this.code,
    required this.nativeName,
  });

  /// `null` means follow the device language.
  final String? code;
  final String nativeName;
}

const supportedLanguageOptions = <AppLanguageOption>[
  AppLanguageOption(code: null, nativeName: 'System'),
  AppLanguageOption(code: 'en', nativeName: 'English'),
  AppLanguageOption(code: 'ro', nativeName: 'Română'),
  AppLanguageOption(code: 'de', nativeName: 'Deutsch'),
  AppLanguageOption(code: 'fr', nativeName: 'Français'),
];

const supportedAppLocales = <Locale>[
  Locale('en'),
  Locale('ro'),
  Locale('de'),
  Locale('fr'),
];
