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
  String get profile => 'Profil';

  @override
  String get changePhoto => 'Schimbă poza';

  @override
  String get chooseFromGallery => 'Alege din galerie';

  @override
  String get takePhoto => 'Fă o poză';

  @override
  String get removePhoto => 'Șterge poza';

  @override
  String get darkMode => 'Mod întunecat';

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
  String get undo => 'Anulează';

  @override
  String categoryDeleted(String name) {
    return '„$name” a fost ștearsă';
  }

  @override
  String itemDeleted(String name) {
    return '„$name” a fost șters/ștearsă';
  }

  @override
  String get contributionDeleted => 'Contribuție ștearsă';

  @override
  String couldNotDeleteCategory(String error) {
    return 'Nu s-a putut șterge categoria: $error';
  }

  @override
  String couldNotDelete(String error) {
    return 'Nu s-a putut șterge: $error';
  }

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
  String get budgetRolloverUsesActuals =>
      'Reportează bugetele din cheltuieli reale';

  @override
  String get budgetRolloverUsesActualsHelp =>
      'Envelope-urile necheltuite folosesc cheltuielile înregistrate. Dezactivează pentru a raporta din plan.';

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
  String get savingsSubtitle =>
      'Obiective, contribuții înregistrate și progres spre țintă';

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
  String get logContribution => 'Înregistrează contribuție';

  @override
  String get editContribution => 'Editează contribuția';

  @override
  String get logContributionHint =>
      'Înregistrează banii puși deoparte pentru acest obiectiv.';

  @override
  String get contributedOn => 'Data contribuției';

  @override
  String savingProgress(String contributed, String target, int percent) {
    return '$contributed din $target · $percent%';
  }

  @override
  String savingContributed(String amount) {
    return 'Contribuit $amount';
  }

  @override
  String savingMoreContributions(int count) {
    return '+$count în plus';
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
  String logSpendFor(String name) {
    return 'Pentru $name';
  }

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

  @override
  String get markAsPaid => 'Marchează ca plătit';

  @override
  String markedAsPaid(String name) {
    return '$name marcat ca plătit';
  }

  @override
  String get spendPending => 'În așteptare sincronizare';

  @override
  String spendSyncFailed(String error) {
    return 'Nu s-a putut sincroniza cheltuiala: $error';
  }

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get exportCsvSubtitle =>
      'Descarcă cheltuielile reale pentru taxe sau foi de calcul';

  @override
  String get exportCsvHelp =>
      'Exportă cheltuielile înregistrate pe o lună sau pe un an ca fișier CSV.';

  @override
  String get exportMonth => 'Lună';

  @override
  String get exportYear => 'An';

  @override
  String get exportDownload => 'Descarcă';

  @override
  String get exportStillLoading =>
      'Datele încă se încarcă. Încearcă din nou imediat.';

  @override
  String exportCsvSubject(String period) {
    return 'Export cheltuieli Budget — $period';
  }

  @override
  String get searchSpendHint => 'Caută cheltuieli';

  @override
  String get searchExpensesHint => 'Caută cheltuieli planificate';

  @override
  String get noSearchResults => 'Niciun rezultat';

  @override
  String get theme => 'Temă';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Deschisă';

  @override
  String get themeDark => 'Întunecată';

  @override
  String get backupData => 'Backup';

  @override
  String get backupDataSubtitle => 'Partajează o copie JSON a tuturor datelor';

  @override
  String get backupShareSubject => 'Backup Budget';

  @override
  String get backupSuccess => 'Backup pregătit pentru partajare';

  @override
  String get backupInProgress => 'Se pregătește backup-ul…';

  @override
  String get restoreData => 'Restaurare';

  @override
  String get restoreDataSubtitle =>
      'Unește un backup JSON în acest cont după id';

  @override
  String get restoreConfirm =>
      'Backup-ul se unește în contul autentificat (upsert după id). Rândurile absente din fișier rămân. Reîncercarea e sigură dacă cade rețeaua. Continui?';

  @override
  String get restoreSuccess => 'Backup restaurat';

  @override
  String get appLockTitle => 'Blocare aplicație';

  @override
  String get appLockSubtitle => 'Introdu PIN-ul pentru a continua';

  @override
  String get appLockSettingsHelp =>
      'Cere PIN sau biometrie la revenirea în aplicație';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinConfirm => 'Confirmă PIN';

  @override
  String get appLockPinToDisable => 'PIN actual';

  @override
  String get appLockPinInvalid => 'PIN-ul trebuie să aibă 4–8 cifre';

  @override
  String get appLockPinMismatch => 'PIN-urile nu coincid';

  @override
  String get appLockWrongPin => 'PIN incorect';

  @override
  String get appLockUnlock => 'Deblochează';

  @override
  String get appLockUseBiometric => 'Folosește biometria';

  @override
  String get appLockBiometricReason => 'Deblochează Budget';

  @override
  String get appLockEnableBiometric => 'Permite biometria';

  @override
  String get appLockEnable => 'Activează blocarea';

  @override
  String get appLockDisable => 'Dezactivează blocarea';

  @override
  String get appLockEnabled => 'Blocare activată';

  @override
  String get appLockDisabled => 'Blocare dezactivată';

  @override
  String get receipt => 'Chitanță';

  @override
  String get receiptAttached => 'Chitanță atașată';

  @override
  String get scanReceipt => 'Scanează chitanța';

  @override
  String get chooseReceipt => 'Alege foto';

  @override
  String get removeReceipt => 'Elimină chitanța';

  @override
  String receiptAmountDetected(String amount) {
    return 'Sumă detectată: $amount';
  }

  @override
  String get receiptAmountNotFound => 'Chitanță salvată — introdu suma manual';

  @override
  String receiptScanFailed(String error) {
    return 'Nu s-a putut scana chitanța: $error';
  }

  @override
  String get premium => 'Premium';

  @override
  String get premiumChecking => 'Se verifică statusul Premium…';

  @override
  String get premiumActive => 'Premium este activ';

  @override
  String get premiumFree =>
      'Plan gratuit — sincronizarea bancară necesită Premium';

  @override
  String premiumUntil(String date) {
    return 'Premium până la $date';
  }

  @override
  String get upgradeToPremium => 'Treci la Premium';

  @override
  String get manageSubscription => 'Gestionează abonamentul';

  @override
  String get refreshEntitlement => 'Reîmprospătează accesul';

  @override
  String get entitlementRefreshed => 'Statusul Premium a fost actualizat';

  @override
  String get premiumCheckoutOpened =>
      'Finalizează plata în browser, apoi reîmprospătează accesul.';

  @override
  String get premiumPortalOpened =>
      'Gestionează facturarea în browser, apoi reîmprospătează accesul.';

  @override
  String get premiumCheckoutOpenFailed => 'Nu s-a putut deschide browserul.';

  @override
  String get premiumRequiredForBank => 'Conectează o bancă cu Premium.';

  @override
  String get premiumFunctionNotConfigured =>
      'Configurează NEON_FUNCTION_URL prin --dart-define.';

  @override
  String get bankSync => 'Sincronizare bancară';

  @override
  String get bankSyncSubtitle =>
      'Conectează conturi, sincronizează tranzacții și revizuiește sugestiile';

  @override
  String get connectBank => 'Conectează banca';

  @override
  String get linkedAccounts => 'Conturi conectate';

  @override
  String get noLinkedAccounts => 'Niciun cont bancar conectat încă.';

  @override
  String get syncBank => 'Sincronizează';

  @override
  String get bankSyncDone => 'Tranzacțiile bancare au fost sincronizate';

  @override
  String get reviewInbox => 'Inbox de revizuire';

  @override
  String get reviewInboxSubtitle =>
      'Confirmă cheltuielile importate înainte să fie salvate';

  @override
  String reviewInboxCount(int count) {
    return '$count de revizuit';
  }

  @override
  String get inboxEmpty => 'Nicio tranzacție de revizuit.';

  @override
  String get confirmTransaction => 'Confirmă';

  @override
  String get ignoreTransaction => 'Ignoră';

  @override
  String get changeCategory => 'Schimbă categoria';

  @override
  String get suggestedCategory => 'Categorie sugerată';

  @override
  String get noSuggestedCategory =>
      'Nicio categorie sugerată — alege una pentru confirmare';

  @override
  String get bankCreditStaysInInbox =>
      'Veniturile rămân în inbox și nu sunt înregistrate ca și cheltuieli.';

  @override
  String get chooseBank => 'Alege o bancă';

  @override
  String get bankCountry => 'Țară';

  @override
  String get bankConnectOpened =>
      'Finalizează autentificarea la bancă în browser, apoi revino aici.';

  @override
  String get noInstitutions => 'Nicio bancă găsită pentru această țară.';

  @override
  String consentExpires(String date) {
    return 'Consimțământul expiră la $date';
  }

  @override
  String get bankAccount => 'Cont';

  @override
  String get transactionConfirmed => 'Salvat la cheltuielile reale';

  @override
  String get transactionIgnored => 'Tranzacție ignorată';

  @override
  String get pickCategoryToConfirm =>
      'Alege o categorie înainte de confirmare.';
}
