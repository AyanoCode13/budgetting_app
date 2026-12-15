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
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get orContinueWith => 'or';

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
  String get spendTrend => 'Spend trend';

  @override
  String get spendTrendSubtitle => 'Income vs expenses over the last 6 months';

  @override
  String get categoryChart => 'Category mix';

  @override
  String get chartPie => 'Pie';

  @override
  String get chartBar => 'Bar';

  @override
  String get noChartData => 'Not enough data for charts yet.';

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
  String get categories => 'Expense categories';

  @override
  String get categoriesSubtitle =>
      'Expense categories, subcategories, and monthly budgets';

  @override
  String get incomeCategories => 'Income categories';

  @override
  String get incomeCategoriesSubtitle =>
      'Salary, dividends, freelance, and more';

  @override
  String get incomeCategory => 'Income category';

  @override
  String get noIncomeCategoriesYet => 'No income categories yet.';

  @override
  String get newIncomeCategory => 'New income category';

  @override
  String get incomeCategoryHint => 'e.g. Salary';

  @override
  String get createIncomeCategoriesFirst =>
      'Create income categories first under More.';

  @override
  String get deleteIncomeCategoryTitle => 'Delete income category?';

  @override
  String deleteIncomeCategoryBody(String name) {
    return 'Delete \"$name\"? Income sources using it must be removed first.';
  }

  @override
  String get uncategorized => 'Uncategorized';

  @override
  String get noCategoriesYet => 'No categories yet.';

  @override
  String get noSubcategories => 'No subcategories';

  @override
  String get newCategory => 'New category';

  @override
  String get newSubcategory => 'New subcategory';

  @override
  String get setBudget => 'Set budget';

  @override
  String setBudgetTitle(String name) {
    return 'Budget for $name';
  }

  @override
  String get setBudgetHelp =>
      'Monthly cap for this category. Unspent amount rolls into the next month.';

  @override
  String get monthlyBudget => 'Monthly budget';

  @override
  String get noBudgetSet => 'No monthly budget';

  @override
  String get clearBudget => 'Clear budget';

  @override
  String budgetCap(String amount) {
    return 'Budget $amount';
  }

  @override
  String budgetWithRollover(String amount, String rollover) {
    return 'Budget $amount (incl. $rollover rolled over)';
  }

  @override
  String budgetRemaining(String amount) {
    return '$amount left';
  }

  @override
  String overBudget(String amount) {
    return '$amount over';
  }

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

  @override
  String get timeSensitive => 'Time sensitive';

  @override
  String get timeSensitiveHelp => 'Remind me before this payment is due';

  @override
  String get notifyDaysBefore => 'Remind me';

  @override
  String notifyDaysOption(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: '1 day before',
      zero: 'On the due day',
    );
    return '$_temp0';
  }

  @override
  String get dueDayOfMonth => 'Due day of month';

  @override
  String dueDayOption(int day) {
    return 'Day $day';
  }

  @override
  String get pickReminderAnchor => 'Pick first due date (series start)';

  @override
  String reminderAnchorDate(String date) {
    return 'Series starts $date';
  }

  @override
  String get reminderNeedsAnchorDate =>
      'Pick a start date for weekly/biweekly reminders.';

  @override
  String get dueSoon => 'Due soon';

  @override
  String get dueToday => 'Due today';

  @override
  String dueInDays(int days, String date) {
    return 'Due in $days days · $date';
  }

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get allowNotificationsHelp =>
      'Needed for payment reminders on this device';

  @override
  String get notificationsUnsupported =>
      'Local reminders are not available on this platform.';

  @override
  String get notificationsEnabled =>
      'Notifications enabled. Reminders will be scheduled.';

  @override
  String get notificationsDenied => 'Notification permission was denied.';

  @override
  String get savings => 'Savings';

  @override
  String get savingsSubtitle => 'Goals and periodic contributions';

  @override
  String get savingsPlanned => 'Savings (planned)';

  @override
  String get addSavingGoal => 'Add saving goal';

  @override
  String get editSavingGoal => 'Edit saving goal';

  @override
  String get addSavingGoalHint => 'Set aside money regularly toward a goal.';

  @override
  String get savingPeriodicAmount => 'Amount per period';

  @override
  String get savingTargetAmountOptional => 'Target amount (optional)';

  @override
  String get savingTargetDateOptional => 'Target date (optional)';

  @override
  String get savingTargetDateHelp =>
      'Planned contributions stop after this month.';

  @override
  String savingGoalTarget(String amount) {
    return 'Target $amount';
  }

  @override
  String get actualSpend => 'Actual spend';

  @override
  String get actualSpendSubtitle => 'Log real spending against your plan';

  @override
  String get actualVsPlanned => 'Actual vs planned';

  @override
  String get actualVsPlannedSubtitle =>
      'Compare logged spend to this month’s plan';

  @override
  String get plannedExpenses => 'Planned expenses';

  @override
  String get spendVariance => 'Vs plan';

  @override
  String get actualRemaining => 'Left after actual spend';

  @override
  String get logSpend => 'Log spend';

  @override
  String get editSpend => 'Edit spend';

  @override
  String get logSpendHint => 'Log what you actually spent this month.';

  @override
  String get spendEntry => 'Spend';

  @override
  String get spentOn => 'Date spent';

  @override
  String get linkPlannedExpenseOptional => 'Link planned expense (optional)';

  @override
  String get noLinkedExpense => 'None (ad hoc)';

  @override
  String plannedVsActual(String planned, String actual) {
    return 'Planned $planned · Actual $actual';
  }
}
