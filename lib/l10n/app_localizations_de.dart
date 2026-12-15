// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Budget';

  @override
  String get signIn => 'Anmelden';

  @override
  String get signUp => 'Registrieren';

  @override
  String get signOut => 'Abmelden';

  @override
  String get createAccount => 'Konto erstellen';

  @override
  String get email => 'E-Mail';

  @override
  String get password => 'Passwort';

  @override
  String get name => 'Name';

  @override
  String get loginSubtitle =>
      'Melde dich an, um Einkommen und wiederkehrende Ausgaben zu planen.';

  @override
  String get emailInvalid => 'Gib eine gültige E-Mail ein';

  @override
  String get passwordTooShort => 'Passwort muss mindestens 8 Zeichen haben';

  @override
  String get nameRequired => 'Gib deinen Namen ein';

  @override
  String get neonNotConfigured =>
      'Konfiguriere NEON_DATA_API_URL und NEON_AUTH_URL über --dart-define.';

  @override
  String get continueWithGoogle => 'Mit Google fortfahren';

  @override
  String get orContinueWith => 'oder';

  @override
  String get home => 'Start';

  @override
  String get expenses => 'Ausgaben';

  @override
  String get income => 'Einnahmen';

  @override
  String get more => 'Mehr';

  @override
  String get thisMonth => 'Dieser Monat';

  @override
  String get leftToSpend => 'Noch verfügbar';

  @override
  String get byCategory => 'Nach Kategorie';

  @override
  String get spendTrend => 'Ausgabentrend';

  @override
  String get spendTrendSubtitle =>
      'Einnahmen vs. Ausgaben der letzten 6 Monate';

  @override
  String get categoryChart => 'Kategorie-Mix';

  @override
  String get chartPie => 'Kreis';

  @override
  String get chartBar => 'Balken';

  @override
  String get noChartData => 'Noch nicht genug Daten für Diagramme.';

  @override
  String get noExpensesThisMonth => 'Noch keine Ausgaben in diesem Monat.';

  @override
  String couldNotLoadBudget(String error) {
    return 'Budget konnte nicht geladen werden: $error';
  }

  @override
  String get addIncomeHint => 'Gehalt oder andere Einnahmen hinzufügen.';

  @override
  String get addExpenseHint => 'Miete, Lebensmittel, Abos und mehr hinzufügen.';

  @override
  String get addIncome => 'Einnahme hinzufügen';

  @override
  String get editIncome => 'Einnahme bearbeiten';

  @override
  String get addExpense => 'Ausgabe hinzufügen';

  @override
  String get editExpense => 'Ausgabe bearbeiten';

  @override
  String get amount => 'Betrag';

  @override
  String get cadence => 'Rhythmus';

  @override
  String get category => 'Kategorie';

  @override
  String get notesOptional => 'Notizen (optional)';

  @override
  String get save => 'Speichern';

  @override
  String get saving => 'Speichern…';

  @override
  String get required => 'Pflichtfeld';

  @override
  String get amountInvalid => 'Gib einen gültigen Betrag ein';

  @override
  String get amountNegative => 'Betrag darf nicht negativ sein';

  @override
  String get pickDate => 'Datum wählen';

  @override
  String get oneTimeNeedsDate => 'Wähle ein Datum für einmalige Ausgaben.';

  @override
  String get createCategoriesFirst => 'Erstelle zuerst Kategorien unter Mehr.';

  @override
  String get categories => 'Ausgabenkategorien';

  @override
  String get categoriesSubtitle =>
      'Ausgabenkategorien, Unterkategorien und Monatsbudgets';

  @override
  String get incomeCategories => 'Einkommens­kategorien';

  @override
  String get incomeCategoriesSubtitle =>
      'Gehalt, Dividenden, Freelance und mehr';

  @override
  String get incomeCategory => 'Einkommens­kategorie';

  @override
  String get noIncomeCategoriesYet => 'Noch keine Einkommens­kategorien.';

  @override
  String get newIncomeCategory => 'Neue Einkommens­kategorie';

  @override
  String get incomeCategoryHint => 'z. B. Gehalt';

  @override
  String get createIncomeCategoriesFirst =>
      'Erstelle zuerst Einkommens­kategorien unter Mehr.';

  @override
  String get deleteIncomeCategoryTitle => 'Einkommens­kategorie löschen?';

  @override
  String deleteIncomeCategoryBody(String name) {
    return '\"$name\" löschen? Einkommensquellen, die sie nutzen, müssen zuerst entfernt werden.';
  }

  @override
  String get uncategorized => 'Ohne Kategorie';

  @override
  String get noCategoriesYet => 'Noch keine Kategorien.';

  @override
  String get noSubcategories => 'Keine Unterkategorien';

  @override
  String get newCategory => 'Neue Kategorie';

  @override
  String get newSubcategory => 'Neue Unterkategorie';

  @override
  String get setBudget => 'Budget festlegen';

  @override
  String setBudgetTitle(String name) {
    return 'Budget für $name';
  }

  @override
  String get setBudgetHelp =>
      'Monatliches Limit für diese Kategorie. Nicht ausgegebenes Budget wird in den nächsten Monat übertragen.';

  @override
  String get monthlyBudget => 'Monatsbudget';

  @override
  String get noBudgetSet => 'Kein Monatsbudget';

  @override
  String get clearBudget => 'Budget entfernen';

  @override
  String budgetCap(String amount) {
    return 'Budget $amount';
  }

  @override
  String budgetWithRollover(String amount, String rollover) {
    return 'Budget $amount (inkl. $rollover Übertragung)';
  }

  @override
  String budgetRemaining(String amount) {
    return '$amount übrig';
  }

  @override
  String overBudget(String amount) {
    return '$amount überzogen';
  }

  @override
  String get add => 'Hinzufügen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get deleteCategoryTitle => 'Kategorie löschen?';

  @override
  String deleteCategoryBody(String name) {
    return '\"$name\" löschen? Zugehörige Ausgaben müssen zuerst entfernt werden.';
  }

  @override
  String get account => 'Konto';

  @override
  String get settings => 'Einstellungen';

  @override
  String get settingsSubtitle => 'Sprache und Währung';

  @override
  String get language => 'Sprache';

  @override
  String get currency => 'Währung';

  @override
  String get systemDefault => 'Systemstandard';

  @override
  String get cadenceWeekly => 'Wöchentlich';

  @override
  String get cadenceBiweekly => 'Zweiwöchentlich';

  @override
  String get cadenceMonthly => 'Monatlich';

  @override
  String get cadenceQuarterly => 'Vierteljährlich';

  @override
  String get cadenceYearly => 'Jährlich';

  @override
  String get cadenceOneTime => 'Einmalig';

  @override
  String get perMonth => '/Mon.';

  @override
  String errorGeneric(String error) {
    return 'Fehler: $error';
  }

  @override
  String get categoryHintTop => 'z. B. Nebenkosten';

  @override
  String get categoryHintChild => 'z. B. Strom';

  @override
  String get previousMonth => 'Vorheriger Monat';

  @override
  String get nextMonth => 'Nächster Monat';

  @override
  String get timeSensitive => 'Zeitkritisch';

  @override
  String get timeSensitiveHelp => 'Erinnere mich vor dem Fälligkeitsdatum';

  @override
  String get notifyDaysBefore => 'Erinnere mich';

  @override
  String notifyDaysOption(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage vorher',
      one: '1 Tag vorher',
      zero: 'Am Fälligkeitstag',
    );
    return '$_temp0';
  }

  @override
  String get dueDayOfMonth => 'Fälligkeitstag im Monat';

  @override
  String dueDayOption(int day) {
    return 'Tag $day';
  }

  @override
  String get pickReminderAnchor => 'Erstes Fälligkeitsdatum wählen';

  @override
  String reminderAnchorDate(String date) {
    return 'Serie beginnt am $date';
  }

  @override
  String get reminderNeedsAnchorDate =>
      'Wähle ein Startdatum für wöchentliche/zweiwöchentliche Erinnerungen.';

  @override
  String get dueSoon => 'Demnächst fällig';

  @override
  String get dueToday => 'Heute fällig';

  @override
  String dueInDays(int days, String date) {
    return 'Fällig in $days Tagen · $date';
  }

  @override
  String get allowNotifications => 'Benachrichtigungen erlauben';

  @override
  String get allowNotificationsHelp =>
      'Erforderlich für Zahlungserinnerungen auf diesem Gerät';

  @override
  String get notificationsUnsupported =>
      'Lokale Erinnerungen sind auf dieser Plattform nicht verfügbar.';

  @override
  String get notificationsEnabled =>
      'Benachrichtigungen aktiviert. Erinnerungen werden geplant.';

  @override
  String get notificationsDenied =>
      'Benachrichtigungsberechtigung wurde verweigert.';

  @override
  String get savings => 'Sparen';

  @override
  String get savingsSubtitle => 'Ziele und regelmäßige Beiträge';

  @override
  String get savingsPlanned => 'Sparen (geplant)';

  @override
  String get addSavingGoal => 'Sparziel hinzufügen';

  @override
  String get editSavingGoal => 'Sparziel bearbeiten';

  @override
  String get addSavingGoalHint => 'Lege regelmäßig Geld für ein Ziel zurück.';

  @override
  String get savingPeriodicAmount => 'Betrag pro Periode';

  @override
  String get savingTargetAmountOptional => 'Zielbetrag (optional)';

  @override
  String get savingTargetDateOptional => 'Zieldatum (optional)';

  @override
  String get savingTargetDateHelp =>
      'Geplante Beiträge enden nach diesem Monat.';

  @override
  String savingGoalTarget(String amount) {
    return 'Ziel $amount';
  }

  @override
  String get actualSpend => 'Tatsächliche Ausgaben';

  @override
  String get actualSpendSubtitle => 'Reale Ausgaben gegen den Plan erfassen';

  @override
  String get actualVsPlanned => 'Ist vs. Plan';

  @override
  String get actualVsPlannedSubtitle =>
      'Erfasste Ausgaben mit dem Monatsplan vergleichen';

  @override
  String get plannedExpenses => 'Geplante Ausgaben';

  @override
  String get spendVariance => 'Vs. Plan';

  @override
  String get actualRemaining => 'Rest nach Ist-Ausgaben';

  @override
  String get logSpend => 'Ausgabe erfassen';

  @override
  String get editSpend => 'Ausgabe bearbeiten';

  @override
  String get logSpendHint =>
      'Erfasse, was du diesen Monat wirklich ausgegeben hast.';

  @override
  String get spendEntry => 'Ausgabe';

  @override
  String get spentOn => 'Ausgabedatum';

  @override
  String get linkPlannedExpenseOptional =>
      'Geplante Ausgabe verknüpfen (optional)';

  @override
  String get noLinkedExpense => 'Keine (ad hoc)';

  @override
  String plannedVsActual(String planned, String actual) {
    return 'Plan $planned · Ist $actual';
  }
}
