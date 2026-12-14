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
  String get categories => 'Kategorien';

  @override
  String get categoriesSubtitle => 'Kategorien und Unterkategorien verwalten';

  @override
  String get noCategoriesYet => 'Noch keine Kategorien.';

  @override
  String get noSubcategories => 'Keine Unterkategorien';

  @override
  String get newCategory => 'Neue Kategorie';

  @override
  String get newSubcategory => 'Neue Unterkategorie';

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
}
