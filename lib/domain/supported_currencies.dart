class AppCurrencyOption {
  const AppCurrencyOption({
    required this.code,
    required this.label,
  });

  final String code;
  final String label;
}

const supportedCurrencyOptions = <AppCurrencyOption>[
  AppCurrencyOption(code: 'EUR', label: 'Euro (EUR)'),
  AppCurrencyOption(code: 'USD', label: 'US Dollar (USD)'),
  AppCurrencyOption(code: 'GBP', label: 'British Pound (GBP)'),
  AppCurrencyOption(code: 'RON', label: 'Romanian Leu (RON)'),
  AppCurrencyOption(code: 'CHF', label: 'Swiss Franc (CHF)'),
  AppCurrencyOption(code: 'PLN', label: 'Polish Złoty (PLN)'),
  AppCurrencyOption(code: 'CAD', label: 'Canadian Dollar (CAD)'),
  AppCurrencyOption(code: 'AUD', label: 'Australian Dollar (AUD)'),
];

const defaultCurrencyCode = 'EUR';
