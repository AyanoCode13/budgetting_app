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
  String get profile => 'Profil';

  @override
  String get changePhoto => 'Foto ändern';

  @override
  String get chooseFromGallery => 'Aus Galerie wählen';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get removePhoto => 'Foto entfernen';

  @override
  String get darkMode => 'Dunkler Modus';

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
  String get undo => 'Rückgängig';

  @override
  String categoryDeleted(String name) {
    return '\"$name\" gelöscht';
  }

  @override
  String itemDeleted(String name) {
    return '\"$name\" gelöscht';
  }

  @override
  String get contributionDeleted => 'Beitrag gelöscht';

  @override
  String couldNotDeleteCategory(String error) {
    return 'Kategorie konnte nicht gelöscht werden: $error';
  }

  @override
  String couldNotDelete(String error) {
    return 'Löschen fehlgeschlagen: $error';
  }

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
  String get budgetRolloverUsesActuals => 'Budgets aus Ist-Ausgaben übertragen';

  @override
  String get budgetRolloverUsesActualsHelp =>
      'Unverbrauchte Kategorie-Envelopes nutzen erfasste Ausgaben. Aus = Übertragung aus dem Plan.';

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
  String get savingsSubtitle =>
      'Ziele, erfasste Beiträge und Fortschritt zum Ziel';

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
  String get logContribution => 'Beitrag erfassen';

  @override
  String get editContribution => 'Beitrag bearbeiten';

  @override
  String get logContributionHint =>
      'Erfasse Geld, das du für dieses Ziel zurückgelegt hast.';

  @override
  String get contributedOn => 'Beitragsdatum';

  @override
  String savingProgress(String contributed, String target, int percent) {
    return '$contributed von $target · $percent%';
  }

  @override
  String savingContributed(String amount) {
    return 'Eingezahlt $amount';
  }

  @override
  String savingMoreContributions(int count) {
    return '+$count weitere';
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
  String logSpendFor(String name) {
    return 'Für $name';
  }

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

  @override
  String get markAsPaid => 'Als bezahlt markieren';

  @override
  String markedAsPaid(String name) {
    return '$name als bezahlt markiert';
  }

  @override
  String get spendPending => 'Wartet auf Sync';

  @override
  String spendSyncFailed(String error) {
    return 'Ausgabe konnte nicht synchronisiert werden: $error';
  }

  @override
  String get exportCsv => 'CSV exportieren';

  @override
  String get exportCsvSubtitle =>
      'Ist-Ausgaben für Steuern oder Tabellen herunterladen';

  @override
  String get exportCsvHelp =>
      'Exportiert erfasste Ausgaben für einen Monat oder ein ganzes Jahr als CSV.';

  @override
  String get exportMonth => 'Monat';

  @override
  String get exportYear => 'Jahr';

  @override
  String get exportDownload => 'Herunterladen';

  @override
  String get exportStillLoading =>
      'Ausgabendaten laden noch. Bitte gleich nochmal versuchen.';

  @override
  String exportCsvSubject(String period) {
    return 'Budget Ausgabenexport — $period';
  }

  @override
  String get searchSpendHint => 'Ausgaben suchen';

  @override
  String get searchExpensesHint => 'Geplante Ausgaben suchen';

  @override
  String get noSearchResults => 'Keine Treffer';

  @override
  String get theme => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get backupData => 'Sicherung';

  @override
  String get backupDataSubtitle => 'JSON-Kopie aller Budgetdaten teilen';

  @override
  String get backupShareSubject => 'Budget-Sicherung';

  @override
  String get backupSuccess => 'Sicherung bereit zum Teilen';

  @override
  String get backupInProgress => 'Sicherung wird vorbereitet…';

  @override
  String get restoreData => 'Wiederherstellen';

  @override
  String get restoreDataSubtitle => 'Backup-JSON per ID in dieses Konto mergen';

  @override
  String get restoreConfirm =>
      'Das Backup wird in dein angemeldetes Konto gemerged (Upsert per ID). Zeilen, die nicht in der Datei sind, bleiben. Bei Netzwerkabbruch ist ein erneuter Versuch sicher. Fortfahren?';

  @override
  String get restoreSuccess => 'Backup wiederhergestellt';

  @override
  String get appLockTitle => 'App-Sperre';

  @override
  String get appLockSubtitle => 'PIN eingeben, um fortzufahren';

  @override
  String get appLockSettingsHelp =>
      'PIN oder Biometrie beim Zurückkehren zur App verlangen';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinConfirm => 'PIN bestätigen';

  @override
  String get appLockPinToDisable => 'Aktuelle PIN';

  @override
  String get appLockPinInvalid => 'PIN muss 4–8 Ziffern haben';

  @override
  String get appLockPinMismatch => 'PINs stimmen nicht überein';

  @override
  String get appLockWrongPin => 'Falsche PIN';

  @override
  String get appLockUnlock => 'Entsperren';

  @override
  String get appLockUseBiometric => 'Biometrie nutzen';

  @override
  String get appLockBiometricReason => 'Budget entsperren';

  @override
  String get appLockEnableBiometric => 'Biometrie erlauben';

  @override
  String get appLockEnable => 'App-Sperre aktivieren';

  @override
  String get appLockDisable => 'App-Sperre deaktivieren';

  @override
  String get appLockEnabled => 'App-Sperre aktiviert';

  @override
  String get appLockDisabled => 'App-Sperre deaktiviert';

  @override
  String get receipt => 'Beleg';

  @override
  String get receiptAttached => 'Beleg angehängt';

  @override
  String get scanReceipt => 'Beleg scannen';

  @override
  String get chooseReceipt => 'Foto wählen';

  @override
  String get removeReceipt => 'Beleg entfernen';

  @override
  String receiptAmountDetected(String amount) {
    return 'Betrag erkannt: $amount';
  }

  @override
  String get receiptAmountNotFound =>
      'Beleg gespeichert — Betrag manuell eingeben';

  @override
  String receiptScanFailed(String error) {
    return 'Beleg konnte nicht gelesen werden: $error';
  }

  @override
  String get premium => 'Premium';

  @override
  String get premiumChecking => 'Premium-Status wird geprüft…';

  @override
  String get premiumActive => 'Premium ist aktiv';

  @override
  String get premiumFree => 'Kostenloser Plan — Banksync erfordert Premium';

  @override
  String premiumUntil(String date) {
    return 'Premium bis $date';
  }

  @override
  String get upgradeToPremium => 'Auf Premium upgraden';

  @override
  String get manageSubscription => 'Abo verwalten';

  @override
  String get refreshEntitlement => 'Berechtigung aktualisieren';

  @override
  String get entitlementRefreshed => 'Premium-Status aktualisiert';

  @override
  String get premiumCheckoutOpened =>
      'Schließe die Zahlung im Browser ab und aktualisiere dann die Berechtigung.';

  @override
  String get premiumPortalOpened =>
      'Verwalte die Abrechnung im Browser und aktualisiere dann die Berechtigung.';

  @override
  String get premiumCheckoutOpenFailed =>
      'Browser konnte nicht geöffnet werden.';

  @override
  String get premiumRequiredForBank => 'Bankkonto mit Premium verbinden.';

  @override
  String get premiumFunctionNotConfigured =>
      'NEON_FUNCTION_URL per --dart-define setzen.';

  @override
  String get bankSync => 'Banksync';

  @override
  String get bankSyncSubtitle =>
      'Konten verbinden, Umsätze synchronisieren und Vorschläge prüfen';

  @override
  String get connectBank => 'Bank verbinden';

  @override
  String get linkedAccounts => 'Verknüpfte Konten';

  @override
  String get noLinkedAccounts => 'Noch keine Bankkonten verknüpft.';

  @override
  String get syncBank => 'Synchronisieren';

  @override
  String get bankSyncDone => 'Bankumsätze synchronisiert';

  @override
  String get reviewInbox => 'Prüf-Posteingang';

  @override
  String get reviewInboxSubtitle =>
      'Importierte Ausgaben vor dem Speichern bestätigen';

  @override
  String reviewInboxCount(int count) {
    return '$count zu prüfen';
  }

  @override
  String get inboxEmpty => 'Keine Umsätze zur Prüfung.';

  @override
  String get confirmTransaction => 'Bestätigen';

  @override
  String get ignoreTransaction => 'Ignorieren';

  @override
  String get changeCategory => 'Kategorie ändern';

  @override
  String get suggestedCategory => 'Vorgeschlagene Kategorie';

  @override
  String get noSuggestedCategory =>
      'Keine vorgeschlagene Kategorie — zum Bestätigen eine wählen';

  @override
  String get bankCreditStaysInInbox =>
      'Einnahmen bleiben im Posteingang und werden nicht als Ausgabe erfasst.';

  @override
  String get chooseBank => 'Bank wählen';

  @override
  String get bankCountry => 'Land';

  @override
  String get bankConnectOpened =>
      'Schließe die Bank-Anmeldung im Browser ab und kehre dann hierher zurück.';

  @override
  String get noInstitutions => 'Keine Banken für dieses Land gefunden.';

  @override
  String consentExpires(String date) {
    return 'Einwilligung läuft ab am $date';
  }

  @override
  String get bankAccount => 'Konto';

  @override
  String get transactionConfirmed => 'In tatsächliche Ausgaben übernommen';

  @override
  String get transactionIgnored => 'Umsatz ignoriert';

  @override
  String get pickCategoryToConfirm =>
      'Wähle vor dem Bestätigen eine Kategorie.';
}
