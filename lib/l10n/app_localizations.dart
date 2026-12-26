import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ro.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('fr'),
    Locale('ro'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get appTitle;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccount;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to plan income and recurring expenses.'**
  String get loginSubtitle;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get emailInvalid;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get nameRequired;

  /// No description provided for @neonNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Configure NEON_DATA_API_URL and NEON_AUTH_URL via --dart-define.'**
  String get neonNotConfigured;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orContinueWith;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @leftToSpend.
  ///
  /// In en, this message translates to:
  /// **'Left to spend'**
  String get leftToSpend;

  /// No description provided for @byCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get byCategory;

  /// No description provided for @spendTrend.
  ///
  /// In en, this message translates to:
  /// **'Spend trend'**
  String get spendTrend;

  /// No description provided for @spendTrendSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Income vs expenses over the last 6 months'**
  String get spendTrendSubtitle;

  /// No description provided for @categoryChart.
  ///
  /// In en, this message translates to:
  /// **'Category mix'**
  String get categoryChart;

  /// No description provided for @chartPie.
  ///
  /// In en, this message translates to:
  /// **'Pie'**
  String get chartPie;

  /// No description provided for @chartBar.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get chartBar;

  /// No description provided for @noChartData.
  ///
  /// In en, this message translates to:
  /// **'Not enough data for charts yet.'**
  String get noChartData;

  /// No description provided for @noExpensesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No expenses for this month yet.'**
  String get noExpensesThisMonth;

  /// No description provided for @couldNotLoadBudget.
  ///
  /// In en, this message translates to:
  /// **'Could not load budget: {error}'**
  String couldNotLoadBudget(String error);

  /// No description provided for @addIncomeHint.
  ///
  /// In en, this message translates to:
  /// **'Add salary or other income sources.'**
  String get addIncomeHint;

  /// No description provided for @addExpenseHint.
  ///
  /// In en, this message translates to:
  /// **'Add rent, groceries, subscriptions, and more.'**
  String get addExpenseHint;

  /// No description provided for @addIncome.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get addIncome;

  /// No description provided for @editIncome.
  ///
  /// In en, this message translates to:
  /// **'Edit income'**
  String get editIncome;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpense;

  /// No description provided for @editExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get editExpense;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @cadence.
  ///
  /// In en, this message translates to:
  /// **'Cadence'**
  String get cadence;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @amountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get amountInvalid;

  /// No description provided for @amountNegative.
  ///
  /// In en, this message translates to:
  /// **'Amount cannot be negative'**
  String get amountNegative;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get pickDate;

  /// No description provided for @oneTimeNeedsDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date for one-time expenses.'**
  String get oneTimeNeedsDate;

  /// No description provided for @createCategoriesFirst.
  ///
  /// In en, this message translates to:
  /// **'Create categories first under More.'**
  String get createCategoriesFirst;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Expense categories'**
  String get categories;

  /// No description provided for @categoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Expense categories, subcategories, and monthly budgets'**
  String get categoriesSubtitle;

  /// No description provided for @incomeCategories.
  ///
  /// In en, this message translates to:
  /// **'Income categories'**
  String get incomeCategories;

  /// No description provided for @incomeCategoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Salary, dividends, freelance, and more'**
  String get incomeCategoriesSubtitle;

  /// No description provided for @incomeCategory.
  ///
  /// In en, this message translates to:
  /// **'Income category'**
  String get incomeCategory;

  /// No description provided for @noIncomeCategoriesYet.
  ///
  /// In en, this message translates to:
  /// **'No income categories yet.'**
  String get noIncomeCategoriesYet;

  /// No description provided for @newIncomeCategory.
  ///
  /// In en, this message translates to:
  /// **'New income category'**
  String get newIncomeCategory;

  /// No description provided for @incomeCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Salary'**
  String get incomeCategoryHint;

  /// No description provided for @createIncomeCategoriesFirst.
  ///
  /// In en, this message translates to:
  /// **'Create income categories first under More.'**
  String get createIncomeCategoriesFirst;

  /// No description provided for @deleteIncomeCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete income category?'**
  String get deleteIncomeCategoryTitle;

  /// No description provided for @deleteIncomeCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Income sources using it must be removed first.'**
  String deleteIncomeCategoryBody(String name);

  /// No description provided for @uncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get uncategorized;

  /// No description provided for @noCategoriesYet.
  ///
  /// In en, this message translates to:
  /// **'No categories yet.'**
  String get noCategoriesYet;

  /// No description provided for @noSubcategories.
  ///
  /// In en, this message translates to:
  /// **'No subcategories'**
  String get noSubcategories;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// No description provided for @newSubcategory.
  ///
  /// In en, this message translates to:
  /// **'New subcategory'**
  String get newSubcategory;

  /// No description provided for @setBudget.
  ///
  /// In en, this message translates to:
  /// **'Set budget'**
  String get setBudget;

  /// No description provided for @setBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget for {name}'**
  String setBudgetTitle(String name);

  /// No description provided for @setBudgetHelp.
  ///
  /// In en, this message translates to:
  /// **'Monthly cap for this category. Unspent amount rolls into the next month.'**
  String get setBudgetHelp;

  /// No description provided for @monthlyBudget.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get monthlyBudget;

  /// No description provided for @noBudgetSet.
  ///
  /// In en, this message translates to:
  /// **'No monthly budget'**
  String get noBudgetSet;

  /// No description provided for @clearBudget.
  ///
  /// In en, this message translates to:
  /// **'Clear budget'**
  String get clearBudget;

  /// No description provided for @budgetCap.
  ///
  /// In en, this message translates to:
  /// **'Budget {amount}'**
  String budgetCap(String amount);

  /// No description provided for @budgetWithRollover.
  ///
  /// In en, this message translates to:
  /// **'Budget {amount} (incl. {rollover} rolled over)'**
  String budgetWithRollover(String amount, String rollover);

  /// No description provided for @budgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budgetRemaining(String amount);

  /// No description provided for @overBudget.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String overBudget(String amount);

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @categoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" deleted'**
  String categoryDeleted(String name);

  /// No description provided for @itemDeleted.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" deleted'**
  String itemDeleted(String name);

  /// No description provided for @contributionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Contribution deleted'**
  String get contributionDeleted;

  /// No description provided for @couldNotDeleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Could not delete category: {error}'**
  String couldNotDeleteCategory(String error);

  /// No description provided for @couldNotDelete.
  ///
  /// In en, this message translates to:
  /// **'Could not delete: {error}'**
  String couldNotDelete(String error);

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get deleteCategoryTitle;

  /// No description provided for @deleteCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Expenses using it must be removed first.'**
  String deleteCategoryBody(String name);

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @budgetRolloverUsesActuals.
  ///
  /// In en, this message translates to:
  /// **'Roll budgets from actual spend'**
  String get budgetRolloverUsesActuals;

  /// No description provided for @budgetRolloverUsesActualsHelp.
  ///
  /// In en, this message translates to:
  /// **'Unspent category envelopes use logged spend. Turn off to roll from the plan instead.'**
  String get budgetRolloverUsesActualsHelp;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Language and currency'**
  String get settingsSubtitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @cadenceWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get cadenceWeekly;

  /// No description provided for @cadenceBiweekly.
  ///
  /// In en, this message translates to:
  /// **'Biweekly'**
  String get cadenceBiweekly;

  /// No description provided for @cadenceMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get cadenceMonthly;

  /// No description provided for @cadenceQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get cadenceQuarterly;

  /// No description provided for @cadenceYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get cadenceYearly;

  /// No description provided for @cadenceOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time'**
  String get cadenceOneTime;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'/mo'**
  String get perMonth;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorGeneric(String error);

  /// No description provided for @categoryHintTop.
  ///
  /// In en, this message translates to:
  /// **'e.g. Utilities'**
  String get categoryHintTop;

  /// No description provided for @categoryHintChild.
  ///
  /// In en, this message translates to:
  /// **'e.g. Electricity'**
  String get categoryHintChild;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @timeSensitive.
  ///
  /// In en, this message translates to:
  /// **'Time sensitive'**
  String get timeSensitive;

  /// No description provided for @timeSensitiveHelp.
  ///
  /// In en, this message translates to:
  /// **'Remind me before this payment is due'**
  String get timeSensitiveHelp;

  /// No description provided for @notifyDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get notifyDaysBefore;

  /// No description provided for @notifyDaysOption.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{On the due day} =1{1 day before} other{{days} days before}}'**
  String notifyDaysOption(int days);

  /// No description provided for @dueDayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Due day of month'**
  String get dueDayOfMonth;

  /// No description provided for @dueDayOption.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String dueDayOption(int day);

  /// No description provided for @pickReminderAnchor.
  ///
  /// In en, this message translates to:
  /// **'Pick first due date (series start)'**
  String get pickReminderAnchor;

  /// No description provided for @reminderAnchorDate.
  ///
  /// In en, this message translates to:
  /// **'Series starts {date}'**
  String reminderAnchorDate(String date);

  /// No description provided for @reminderNeedsAnchorDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a start date for weekly/biweekly reminders.'**
  String get reminderNeedsAnchorDate;

  /// No description provided for @dueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get dueSoon;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @dueInDays.
  ///
  /// In en, this message translates to:
  /// **'Due in {days} days · {date}'**
  String dueInDays(int days, String date);

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get allowNotifications;

  /// No description provided for @allowNotificationsHelp.
  ///
  /// In en, this message translates to:
  /// **'Needed for payment reminders on this device'**
  String get allowNotificationsHelp;

  /// No description provided for @notificationsUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Local reminders are not available on this platform.'**
  String get notificationsUnsupported;

  /// No description provided for @notificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled. Reminders will be scheduled.'**
  String get notificationsEnabled;

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission was denied.'**
  String get notificationsDenied;

  /// No description provided for @savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savings;

  /// No description provided for @savingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Goals, logged contributions, and progress to target'**
  String get savingsSubtitle;

  /// No description provided for @savingsPlanned.
  ///
  /// In en, this message translates to:
  /// **'Savings (planned)'**
  String get savingsPlanned;

  /// No description provided for @addSavingGoal.
  ///
  /// In en, this message translates to:
  /// **'Add saving goal'**
  String get addSavingGoal;

  /// No description provided for @editSavingGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit saving goal'**
  String get editSavingGoal;

  /// No description provided for @addSavingGoalHint.
  ///
  /// In en, this message translates to:
  /// **'Set aside money regularly toward a goal.'**
  String get addSavingGoalHint;

  /// No description provided for @savingPeriodicAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount per period'**
  String get savingPeriodicAmount;

  /// No description provided for @savingTargetAmountOptional.
  ///
  /// In en, this message translates to:
  /// **'Target amount (optional)'**
  String get savingTargetAmountOptional;

  /// No description provided for @savingTargetDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Target date (optional)'**
  String get savingTargetDateOptional;

  /// No description provided for @savingTargetDateHelp.
  ///
  /// In en, this message translates to:
  /// **'Planned contributions stop after this month.'**
  String get savingTargetDateHelp;

  /// No description provided for @savingGoalTarget.
  ///
  /// In en, this message translates to:
  /// **'Target {amount}'**
  String savingGoalTarget(String amount);

  /// No description provided for @logContribution.
  ///
  /// In en, this message translates to:
  /// **'Log contribution'**
  String get logContribution;

  /// No description provided for @editContribution.
  ///
  /// In en, this message translates to:
  /// **'Edit contribution'**
  String get editContribution;

  /// No description provided for @logContributionHint.
  ///
  /// In en, this message translates to:
  /// **'Log money you’ve set aside toward this goal.'**
  String get logContributionHint;

  /// No description provided for @contributedOn.
  ///
  /// In en, this message translates to:
  /// **'Date contributed'**
  String get contributedOn;

  /// No description provided for @savingProgress.
  ///
  /// In en, this message translates to:
  /// **'{contributed} of {target} · {percent}%'**
  String savingProgress(String contributed, String target, int percent);

  /// No description provided for @savingContributed.
  ///
  /// In en, this message translates to:
  /// **'Contributed {amount}'**
  String savingContributed(String amount);

  /// No description provided for @savingMoreContributions.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String savingMoreContributions(int count);

  /// No description provided for @actualSpend.
  ///
  /// In en, this message translates to:
  /// **'Actual spend'**
  String get actualSpend;

  /// No description provided for @actualSpendSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log real spending against your plan'**
  String get actualSpendSubtitle;

  /// No description provided for @actualVsPlanned.
  ///
  /// In en, this message translates to:
  /// **'Actual vs planned'**
  String get actualVsPlanned;

  /// No description provided for @actualVsPlannedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compare logged spend to this month’s plan'**
  String get actualVsPlannedSubtitle;

  /// No description provided for @plannedExpenses.
  ///
  /// In en, this message translates to:
  /// **'Planned expenses'**
  String get plannedExpenses;

  /// No description provided for @spendVariance.
  ///
  /// In en, this message translates to:
  /// **'Vs plan'**
  String get spendVariance;

  /// No description provided for @actualRemaining.
  ///
  /// In en, this message translates to:
  /// **'Left after actual spend'**
  String get actualRemaining;

  /// No description provided for @logSpend.
  ///
  /// In en, this message translates to:
  /// **'Log spend'**
  String get logSpend;

  /// No description provided for @editSpend.
  ///
  /// In en, this message translates to:
  /// **'Edit spend'**
  String get editSpend;

  /// No description provided for @logSpendHint.
  ///
  /// In en, this message translates to:
  /// **'Log what you actually spent this month.'**
  String get logSpendHint;

  /// No description provided for @logSpendFor.
  ///
  /// In en, this message translates to:
  /// **'For {name}'**
  String logSpendFor(String name);

  /// No description provided for @spendEntry.
  ///
  /// In en, this message translates to:
  /// **'Spend'**
  String get spendEntry;

  /// No description provided for @spentOn.
  ///
  /// In en, this message translates to:
  /// **'Date spent'**
  String get spentOn;

  /// No description provided for @linkPlannedExpenseOptional.
  ///
  /// In en, this message translates to:
  /// **'Link planned expense (optional)'**
  String get linkPlannedExpenseOptional;

  /// No description provided for @noLinkedExpense.
  ///
  /// In en, this message translates to:
  /// **'None (ad hoc)'**
  String get noLinkedExpense;

  /// No description provided for @plannedVsActual.
  ///
  /// In en, this message translates to:
  /// **'Planned {planned} · Actual {actual}'**
  String plannedVsActual(String planned, String actual);

  /// No description provided for @markAsPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid'**
  String get markAsPaid;

  /// No description provided for @markedAsPaid.
  ///
  /// In en, this message translates to:
  /// **'Marked {name} as paid'**
  String markedAsPaid(String name);

  /// No description provided for @spendPending.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get spendPending;

  /// No description provided for @spendSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sync spend: {error}'**
  String spendSyncFailed(String error);

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @exportCsvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download actual spend for taxes or spreadsheets'**
  String get exportCsvSubtitle;

  /// No description provided for @exportCsvHelp.
  ///
  /// In en, this message translates to:
  /// **'Exports logged spend for a month or full year as a CSV file.'**
  String get exportCsvHelp;

  /// No description provided for @exportMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get exportMonth;

  /// No description provided for @exportYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get exportYear;

  /// No description provided for @exportDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get exportDownload;

  /// No description provided for @exportStillLoading.
  ///
  /// In en, this message translates to:
  /// **'Still loading spend data. Try again in a moment.'**
  String get exportStillLoading;

  /// No description provided for @exportCsvSubject.
  ///
  /// In en, this message translates to:
  /// **'Budget spend export — {period}'**
  String exportCsvSubject(String period);

  /// No description provided for @searchSpendHint.
  ///
  /// In en, this message translates to:
  /// **'Search spend'**
  String get searchSpendHint;

  /// No description provided for @searchExpensesHint.
  ///
  /// In en, this message translates to:
  /// **'Search expenses'**
  String get searchExpensesHint;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noSearchResults;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @backupData.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupData;

  /// No description provided for @backupDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share a JSON copy of all your budget data'**
  String get backupDataSubtitle;

  /// No description provided for @backupShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Budget backup'**
  String get backupShareSubject;

  /// No description provided for @backupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup ready to share'**
  String get backupSuccess;

  /// No description provided for @backupInProgress.
  ///
  /// In en, this message translates to:
  /// **'Preparing backup…'**
  String get backupInProgress;

  /// No description provided for @restoreData.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreData;

  /// No description provided for @restoreDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Merge a backup JSON into this account by id'**
  String get restoreDataSubtitle;

  /// No description provided for @restoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'This merges the backup into your signed-in account (upsert by id). Existing rows not in the file are kept. Retry is safe if the network drops. Continue?'**
  String get restoreConfirm;

  /// No description provided for @restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restoreSuccess;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLockTitle;

  /// No description provided for @appLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to continue'**
  String get appLockSubtitle;

  /// No description provided for @appLockSettingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Require PIN or biometrics when returning to the app'**
  String get appLockSettingsHelp;

  /// No description provided for @appLockPinLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get appLockPinLabel;

  /// No description provided for @appLockPinConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get appLockPinConfirm;

  /// No description provided for @appLockPinToDisable.
  ///
  /// In en, this message translates to:
  /// **'Current PIN'**
  String get appLockPinToDisable;

  /// No description provided for @appLockPinInvalid.
  ///
  /// In en, this message translates to:
  /// **'PIN must be 4–8 digits'**
  String get appLockPinInvalid;

  /// No description provided for @appLockPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get appLockPinMismatch;

  /// No description provided for @appLockWrongPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN'**
  String get appLockWrongPin;

  /// No description provided for @appLockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get appLockUnlock;

  /// No description provided for @appLockUseBiometric.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics'**
  String get appLockUseBiometric;

  /// No description provided for @appLockBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Budget'**
  String get appLockBiometricReason;

  /// No description provided for @appLockEnableBiometric.
  ///
  /// In en, this message translates to:
  /// **'Allow biometrics'**
  String get appLockEnableBiometric;

  /// No description provided for @appLockEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable app lock'**
  String get appLockEnable;

  /// No description provided for @appLockDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable app lock'**
  String get appLockDisable;

  /// No description provided for @appLockEnabled.
  ///
  /// In en, this message translates to:
  /// **'App lock enabled'**
  String get appLockEnabled;

  /// No description provided for @appLockDisabled.
  ///
  /// In en, this message translates to:
  /// **'App lock disabled'**
  String get appLockDisabled;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @receiptAttached.
  ///
  /// In en, this message translates to:
  /// **'Receipt attached'**
  String get receiptAttached;

  /// No description provided for @scanReceipt.
  ///
  /// In en, this message translates to:
  /// **'Scan receipt'**
  String get scanReceipt;

  /// No description provided for @chooseReceipt.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get chooseReceipt;

  /// No description provided for @removeReceipt.
  ///
  /// In en, this message translates to:
  /// **'Remove receipt'**
  String get removeReceipt;

  /// No description provided for @receiptAmountDetected.
  ///
  /// In en, this message translates to:
  /// **'Amount detected: {amount}'**
  String receiptAmountDetected(String amount);

  /// No description provided for @receiptAmountNotFound.
  ///
  /// In en, this message translates to:
  /// **'Receipt saved — enter the amount manually'**
  String get receiptAmountNotFound;

  /// No description provided for @receiptScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not scan receipt: {error}'**
  String receiptScanFailed(String error);

  /// No description provided for @premium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premium;

  /// No description provided for @premiumChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking Premium status…'**
  String get premiumChecking;

  /// No description provided for @premiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium is active'**
  String get premiumActive;

  /// No description provided for @premiumFree.
  ///
  /// In en, this message translates to:
  /// **'Free plan — bank sync requires Premium'**
  String get premiumFree;

  /// No description provided for @premiumUntil.
  ///
  /// In en, this message translates to:
  /// **'Premium until {date}'**
  String premiumUntil(String date);

  /// No description provided for @upgradeToPremium.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get upgradeToPremium;

  /// No description provided for @manageSubscription.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get manageSubscription;

  /// No description provided for @refreshEntitlement.
  ///
  /// In en, this message translates to:
  /// **'Refresh entitlement'**
  String get refreshEntitlement;

  /// No description provided for @entitlementRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Premium status updated'**
  String get entitlementRefreshed;

  /// No description provided for @premiumCheckoutOpened.
  ///
  /// In en, this message translates to:
  /// **'Finish checkout in the browser, then refresh entitlement.'**
  String get premiumCheckoutOpened;

  /// No description provided for @premiumPortalOpened.
  ///
  /// In en, this message translates to:
  /// **'Manage billing in the browser, then refresh entitlement.'**
  String get premiumPortalOpened;

  /// No description provided for @premiumCheckoutOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the browser.'**
  String get premiumCheckoutOpenFailed;

  /// No description provided for @premiumRequiredForBank.
  ///
  /// In en, this message translates to:
  /// **'Connect a bank with Premium.'**
  String get premiumRequiredForBank;

  /// No description provided for @premiumFunctionNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Configure NEON_FUNCTION_URL via --dart-define.'**
  String get premiumFunctionNotConfigured;

  /// No description provided for @bankSync.
  ///
  /// In en, this message translates to:
  /// **'Bank sync'**
  String get bankSync;

  /// No description provided for @bankSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect accounts, sync transactions, and review suggestions'**
  String get bankSyncSubtitle;

  /// No description provided for @connectBank.
  ///
  /// In en, this message translates to:
  /// **'Connect bank'**
  String get connectBank;

  /// No description provided for @linkedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Linked accounts'**
  String get linkedAccounts;

  /// No description provided for @noLinkedAccounts.
  ///
  /// In en, this message translates to:
  /// **'No bank accounts linked yet.'**
  String get noLinkedAccounts;

  /// No description provided for @syncBank.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncBank;

  /// No description provided for @bankSyncDone.
  ///
  /// In en, this message translates to:
  /// **'Bank transactions synced'**
  String get bankSyncDone;

  /// No description provided for @reviewInbox.
  ///
  /// In en, this message translates to:
  /// **'Review inbox'**
  String get reviewInbox;

  /// No description provided for @reviewInboxSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm imported spend before it is saved'**
  String get reviewInboxSubtitle;

  /// No description provided for @reviewInboxCount.
  ///
  /// In en, this message translates to:
  /// **'{count} to review'**
  String reviewInboxCount(int count);

  /// No description provided for @inboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions waiting for review.'**
  String get inboxEmpty;

  /// No description provided for @confirmTransaction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmTransaction;

  /// No description provided for @ignoreTransaction.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get ignoreTransaction;

  /// No description provided for @changeCategory.
  ///
  /// In en, this message translates to:
  /// **'Change category'**
  String get changeCategory;

  /// No description provided for @suggestedCategory.
  ///
  /// In en, this message translates to:
  /// **'Suggested category'**
  String get suggestedCategory;

  /// No description provided for @noSuggestedCategory.
  ///
  /// In en, this message translates to:
  /// **'No suggested category — pick one to confirm'**
  String get noSuggestedCategory;

  /// No description provided for @bankCreditStaysInInbox.
  ///
  /// In en, this message translates to:
  /// **'Income stays in the inbox and is not logged as spend.'**
  String get bankCreditStaysInInbox;

  /// No description provided for @chooseBank.
  ///
  /// In en, this message translates to:
  /// **'Choose a bank'**
  String get chooseBank;

  /// No description provided for @bankCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get bankCountry;

  /// No description provided for @bankConnectOpened.
  ///
  /// In en, this message translates to:
  /// **'Finish bank sign-in in the browser, then return here.'**
  String get bankConnectOpened;

  /// No description provided for @noInstitutions.
  ///
  /// In en, this message translates to:
  /// **'No banks found for this country.'**
  String get noInstitutions;

  /// No description provided for @consentExpires.
  ///
  /// In en, this message translates to:
  /// **'Consent expires {date}'**
  String consentExpires(String date);

  /// No description provided for @bankAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get bankAccount;

  /// No description provided for @transactionConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Saved to actual spend'**
  String get transactionConfirmed;

  /// No description provided for @transactionIgnored.
  ///
  /// In en, this message translates to:
  /// **'Transaction ignored'**
  String get transactionIgnored;

  /// No description provided for @pickCategoryToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Choose a category before confirming.'**
  String get pickCategoryToConfirm;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'fr', 'ro'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'ro':
      return AppLocalizationsRo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
