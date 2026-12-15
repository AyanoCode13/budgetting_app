// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appTitle => 'Buget';

  @override
  String get signIn => 'Autentificare';

  @override
  String get signUp => 'Înregistrare';

  @override
  String get signOut => 'Deconectare';

  @override
  String get createAccount => 'Creează un cont';

  @override
  String get email => 'Email';

  @override
  String get password => 'Parolă';

  @override
  String get name => 'Nume';

  @override
  String get loginSubtitle =>
      'Autentifică-te pentru a planifica veniturile și cheltuielile recurente.';

  @override
  String get emailInvalid => 'Introdu un email valid';

  @override
  String get passwordTooShort => 'Parola trebuie să aibă cel puțin 8 caractere';

  @override
  String get nameRequired => 'Introdu numele';

  @override
  String get neonNotConfigured =>
      'Configurează NEON_DATA_API_URL și NEON_AUTH_URL prin --dart-define.';

  @override
  String get continueWithGoogle => 'Continuă cu Google';

  @override
  String get orContinueWith => 'sau';

  @override
  String get home => 'Acasă';

  @override
  String get expenses => 'Cheltuieli';

  @override
  String get income => 'Venituri';

  @override
  String get more => 'Mai mult';

  @override
  String get thisMonth => 'Luna aceasta';

  @override
  String get leftToSpend => 'Rămas de cheltuit';

  @override
  String get byCategory => 'Pe categorii';

  @override
  String get spendTrend => 'Tendință cheltuieli';

  @override
  String get spendTrendSubtitle => 'Venituri vs cheltuieli în ultimele 6 luni';

  @override
  String get categoryChart => 'Mix pe categorii';

  @override
  String get chartPie => 'Plăcintă';

  @override
  String get chartBar => 'Bare';

  @override
  String get noChartData => 'Nu sunt destule date pentru grafice încă.';

  @override
  String get noExpensesThisMonth => 'Nicio cheltuială în această lună.';

  @override
  String couldNotLoadBudget(String error) {
    return 'Nu s-a putut încărca bugetul: $error';
  }

  @override
  String get addIncomeHint => 'Adaugă salariu sau alte surse de venit.';

  @override
  String get addExpenseHint => 'Adaugă chirie, alimente, abonamente și altele.';

  @override
  String get addIncome => 'Adaugă venit';

  @override
  String get editIncome => 'Editează venitul';

  @override
  String get addExpense => 'Adaugă cheltuială';

  @override
  String get editExpense => 'Editează cheltuiala';

  @override
  String get amount => 'Sumă';

  @override
  String get cadence => 'Frecvență';

  @override
  String get category => 'Categorie';

  @override
  String get notesOptional => 'Note (opțional)';

  @override
  String get save => 'Salvează';

  @override
  String get saving => 'Se salvează…';

  @override
  String get required => 'Obligatoriu';

  @override
  String get amountInvalid => 'Introdu o sumă validă';

  @override
  String get amountNegative => 'Suma nu poate fi negativă';

  @override
  String get pickDate => 'Alege data';

  @override
  String get oneTimeNeedsDate => 'Alege o dată pentru cheltuielile unice.';

  @override
  String get createCategoriesFirst =>
      'Creează mai întâi categorii din Mai mult.';

  @override
  String get categories => 'Categorii de cheltuieli';

  @override
  String get categoriesSubtitle =>
      'Categorii de cheltuieli, subcategorii și bugete lunare';

  @override
  String get incomeCategories => 'Categorii de venituri';

  @override
  String get incomeCategoriesSubtitle =>
      'Salariu, dividende, freelance și altele';

  @override
  String get incomeCategory => 'Categorie de venit';

  @override
  String get noIncomeCategoriesYet => 'Nicio categorie de venit încă.';

  @override
  String get newIncomeCategory => 'Categorie de venit nouă';

  @override
  String get incomeCategoryHint => 'ex. Salariu';

  @override
  String get createIncomeCategoriesFirst =>
      'Creează mai întâi categorii de venituri în Mai mult.';

  @override
  String get deleteIncomeCategoryTitle => 'Ștergi categoria de venit?';

  @override
  String deleteIncomeCategoryBody(String name) {
    return 'Ștergi \"$name\"? Sursele de venit care o folosesc trebuie eliminate mai întâi.';
  }

  @override
  String get uncategorized => 'Fără categorie';

  @override
  String get noCategoriesYet => 'Nicio categorie încă.';

  @override
  String get noSubcategories => 'Nicio subcategorie';

  @override
  String get newCategory => 'Categorie nouă';

  @override
  String get newSubcategory => 'Subcategorie nouă';

  @override
  String get setBudget => 'Setează buget';

  @override
  String setBudgetTitle(String name) {
    return 'Buget pentru $name';
  }

  @override
  String get setBudgetHelp =>
      'Limită lunară pentru această categorie. Suma necheltuită trece în luna următoare.';

  @override
  String get monthlyBudget => 'Buget lunar';

  @override
  String get noBudgetSet => 'Fără buget lunar';

  @override
  String get clearBudget => 'Șterge bugetul';

  @override
  String budgetCap(String amount) {
    return 'Buget $amount';
  }

  @override
  String budgetWithRollover(String amount, String rollover) {
    return 'Buget $amount (incl. $rollover reportat)';
  }

  @override
  String budgetRemaining(String amount) {
    return '$amount rămas';
  }

  @override
  String overBudget(String amount) {
    return '$amount depășit';
  }

  @override
  String get add => 'Adaugă';

  @override
  String get cancel => 'Anulează';

  @override
  String get delete => 'Șterge';

  @override
  String get deleteCategoryTitle => 'Ștergi categoria?';

  @override
  String deleteCategoryBody(String name) {
    return 'Ștergi \"$name\"? Cheltuielile care o folosesc trebuie eliminate mai întâi.';
  }

  @override
  String get account => 'Cont';

  @override
  String get settings => 'Setări';

  @override
  String get settingsSubtitle => 'Limbă și monedă';

  @override
  String get language => 'Limbă';

  @override
  String get currency => 'Monedă';

  @override
  String get systemDefault => 'Implicit sistem';

  @override
  String get cadenceWeekly => 'Săptămânal';

  @override
  String get cadenceBiweekly => 'La două săptămâni';

  @override
  String get cadenceMonthly => 'Lunar';

  @override
  String get cadenceQuarterly => 'Trimestrial';

  @override
  String get cadenceYearly => 'Anual';

  @override
  String get cadenceOneTime => 'O singură dată';

  @override
  String get perMonth => '/lună';

  @override
  String errorGeneric(String error) {
    return 'Eroare: $error';
  }

  @override
  String get categoryHintTop => 'ex. Utilități';

  @override
  String get categoryHintChild => 'ex. Electricitate';

  @override
  String get previousMonth => 'Luna anterioară';

  @override
  String get nextMonth => 'Luna următoare';

  @override
  String get timeSensitive => 'Sensibil la timp';

  @override
  String get timeSensitiveHelp => 'Reamintește-mi înainte de scadență';

  @override
  String get notifyDaysBefore => 'Reamintește-mi';

  @override
  String notifyDaysOption(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Cu $days zile înainte',
      one: 'Cu 1 zi înainte',
      zero: 'În ziua scadenței',
    );
    return '$_temp0';
  }

  @override
  String get dueDayOfMonth => 'Ziua scadenței din lună';

  @override
  String dueDayOption(int day) {
    return 'Ziua $day';
  }

  @override
  String get pickReminderAnchor => 'Alege prima dată de scadență';

  @override
  String reminderAnchorDate(String date) {
    return 'Seria începe pe $date';
  }

  @override
  String get reminderNeedsAnchorDate =>
      'Alege o dată de start pentru reminder-ele săptămânale/bisăptămânale.';

  @override
  String get dueSoon => 'În curând';

  @override
  String get dueToday => 'Scadent azi';

  @override
  String dueInDays(int days, String date) {
    return 'Scadent în $days zile · $date';
  }

  @override
  String get allowNotifications => 'Permite notificări';

  @override
  String get allowNotificationsHelp =>
      'Necesar pentru reminder-ele de plăți pe acest dispozitiv';

  @override
  String get notificationsUnsupported =>
      'Reminder-ele locale nu sunt disponibile pe această platformă.';

  @override
  String get notificationsEnabled =>
      'Notificările sunt activate. Reminder-ele vor fi programate.';

  @override
  String get notificationsDenied =>
      'Permisiunea pentru notificări a fost refuzată.';

  @override
  String get savings => 'Economii';

  @override
  String get savingsSubtitle => 'Obiective și contribuții periodice';

  @override
  String get savingsPlanned => 'Economii (planificate)';

  @override
  String get addSavingGoal => 'Adaugă obiectiv de economisire';

  @override
  String get editSavingGoal => 'Editează obiectiv';

  @override
  String get addSavingGoalHint =>
      'Pune deoparte bani regulat pentru un obiectiv.';

  @override
  String get savingPeriodicAmount => 'Sumă per perioadă';

  @override
  String get savingTargetAmountOptional => 'Sumă țintă (opțional)';

  @override
  String get savingTargetDateOptional => 'Dată țintă (opțional)';

  @override
  String get savingTargetDateHelp =>
      'Contribuțiile planificate se opresc după această lună.';

  @override
  String savingGoalTarget(String amount) {
    return 'Țintă $amount';
  }

  @override
  String get actualSpend => 'Cheltuieli reale';

  @override
  String get actualSpendSubtitle =>
      'Înregistrează cheltuielile reale față de plan';

  @override
  String get actualVsPlanned => 'Real vs planificat';

  @override
  String get actualVsPlannedSubtitle =>
      'Compară cheltuielile înregistrate cu planul lunii';

  @override
  String get plannedExpenses => 'Cheltuieli planificate';

  @override
  String get spendVariance => 'Față de plan';

  @override
  String get actualRemaining => 'Rămas după cheltuieli reale';

  @override
  String get logSpend => 'Înregistrează cheltuială';

  @override
  String get editSpend => 'Editează cheltuiala';

  @override
  String get logSpendHint =>
      'Înregistrează ce ai cheltuit efectiv luna aceasta.';

  @override
  String get spendEntry => 'Cheltuială';

  @override
  String get spentOn => 'Data cheltuielii';

  @override
  String get linkPlannedExpenseOptional =>
      'Leagă de cheltuiala planificată (opțional)';

  @override
  String get noLinkedExpense => 'Niciuna (ad-hoc)';

  @override
  String plannedVsActual(String planned, String actual) {
    return 'Planificat $planned · Real $actual';
  }
}
