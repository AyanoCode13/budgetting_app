// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Budget';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String get signOut => 'Sign out';

  @override
  String get createAccount => 'Create an account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get name => 'Name';

  @override
  String get loginSubtitle => 'Sign in to plan income and recurring expenses.';

  @override
  String get emailInvalid => 'Enter a valid email';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters';

  @override
  String get nameRequired => 'Enter your name';

  @override
  String get neonNotConfigured =>
      'Configure NEON_DATA_API_URL and NEON_AUTH_URL via --dart-define.';

  @override
  String get home => 'Home';

  @override
  String get expenses => 'Expenses';

  @override
  String get income => 'Income';

  @override
  String get more => 'More';

  @override
  String get thisMonth => 'This month';

  @override
  String get leftToSpend => 'Left to spend';

  @override
  String get byCategory => 'By category';

  @override
  String get noExpensesThisMonth => 'No expenses for this month yet.';

  @override
  String couldNotLoadBudget(String error) {
    return 'Could not load budget: $error';
  }

  @override
  String get addIncomeHint => 'Add salary or other income sources.';

  @override
  String get addExpenseHint => 'Add rent, groceries, subscriptions, and more.';

  @override
  String get addIncome => 'Add income';

  @override
  String get editIncome => 'Edit income';

  @override
  String get addExpense => 'Add expense';

  @override
  String get editExpense => 'Edit expense';

  @override
  String get amount => 'Amount';

  @override
  String get cadence => 'Cadence';

  @override
  String get category => 'Category';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving…';

  @override
  String get required => 'Required';

  @override
  String get amountInvalid => 'Enter a valid amount';

  @override
  String get amountNegative => 'Amount cannot be negative';

  @override
  String get pickDate => 'Pick date';

  @override
  String get oneTimeNeedsDate => 'Pick a date for one-time expenses.';

  @override
  String get createCategoriesFirst => 'Create categories first under More.';

  @override
  String get categories => 'Categories';

  @override
  String get categoriesSubtitle => 'Manage categories and subcategories';

  @override
  String get noCategoriesYet => 'No categories yet.';

  @override
  String get noSubcategories => 'No subcategories';

  @override
  String get newCategory => 'New category';

  @override
  String get newSubcategory => 'New subcategory';

  @override
  String get add => 'Add';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get deleteCategoryTitle => 'Delete category?';

  @override
  String deleteCategoryBody(String name) {
    return 'Delete \"$name\"? Expenses using it must be removed first.';
  }

  @override
  String get account => 'Account';

  @override
  String get settings => 'Settings';

  @override
  String get settingsSubtitle => 'Language and currency';

  @override
  String get language => 'Language';

  @override
  String get currency => 'Currency';

  @override
  String get systemDefault => 'System default';

  @override
  String get cadenceWeekly => 'Weekly';

  @override
  String get cadenceBiweekly => 'Biweekly';

  @override
  String get cadenceMonthly => 'Monthly';

  @override
  String get cadenceQuarterly => 'Quarterly';

  @override
  String get cadenceYearly => 'Yearly';

  @override
  String get cadenceOneTime => 'One-time';

  @override
  String get perMonth => '/mo';

  @override
  String errorGeneric(String error) {
    return 'Error: $error';
  }

  @override
  String get categoryHintTop => 'e.g. Utilities';

  @override
  String get categoryHintChild => 'e.g. Electricity';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';
}
