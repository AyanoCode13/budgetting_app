// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Budget';

  @override
  String get signIn => 'Connexion';

  @override
  String get signUp => 'Créer un compte';

  @override
  String get signOut => 'Déconnexion';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get name => 'Nom';

  @override
  String get loginSubtitle =>
      'Connectez-vous pour planifier revenus et dépenses récurrentes.';

  @override
  String get emailInvalid => 'Saisissez un e-mail valide';

  @override
  String get passwordTooShort =>
      'Le mot de passe doit contenir au moins 8 caractères';

  @override
  String get nameRequired => 'Saisissez votre nom';

  @override
  String get neonNotConfigured =>
      'Configurez NEON_DATA_API_URL et NEON_AUTH_URL via --dart-define.';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get orContinueWith => 'ou';

  @override
  String get home => 'Accueil';

  @override
  String get expenses => 'Dépenses';

  @override
  String get income => 'Revenus';

  @override
  String get more => 'Plus';

  @override
  String get profile => 'Profil';

  @override
  String get changePhoto => 'Changer la photo';

  @override
  String get chooseFromGallery => 'Choisir depuis la galerie';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get removePhoto => 'Supprimer la photo';

  @override
  String get darkMode => 'Mode sombre';

  @override
  String get thisMonth => 'Ce mois-ci';

  @override
  String get leftToSpend => 'Reste à dépenser';

  @override
  String get byCategory => 'Par catégorie';

  @override
  String get spendTrend => 'Tendance des dépenses';

  @override
  String get spendTrendSubtitle =>
      'Revenus vs dépenses sur les 6 derniers mois';

  @override
  String get categoryChart => 'Répartition par catégorie';

  @override
  String get chartPie => 'Camembert';

  @override
  String get chartBar => 'Barres';

  @override
  String get noChartData => 'Pas encore assez de données pour les graphiques.';

  @override
  String get noExpensesThisMonth => 'Aucune dépense pour ce mois.';

  @override
  String couldNotLoadBudget(String error) {
    return 'Impossible de charger le budget : $error';
  }

  @override
  String get addIncomeHint =>
      'Ajoutez un salaire ou d\'autres sources de revenus.';

  @override
  String get addExpenseHint => 'Ajoutez loyer, courses, abonnements, etc.';

  @override
  String get addIncome => 'Ajouter un revenu';

  @override
  String get editIncome => 'Modifier le revenu';

  @override
  String get addExpense => 'Ajouter une dépense';

  @override
  String get editExpense => 'Modifier la dépense';

  @override
  String get amount => 'Montant';

  @override
  String get cadence => 'Fréquence';

  @override
  String get category => 'Catégorie';

  @override
  String get notesOptional => 'Notes (facultatif)';

  @override
  String get save => 'Enregistrer';

  @override
  String get saving => 'Enregistrement…';

  @override
  String get required => 'Obligatoire';

  @override
  String get amountInvalid => 'Saisissez un montant valide';

  @override
  String get amountNegative => 'Le montant ne peut pas être négatif';

  @override
  String get pickDate => 'Choisir une date';

  @override
  String get oneTimeNeedsDate =>
      'Choisissez une date pour les dépenses ponctuelles.';

  @override
  String get createCategoriesFirst =>
      'Créez d\'abord des catégories dans Plus.';

  @override
  String get categories => 'Catégories de dépenses';

  @override
  String get categoriesSubtitle =>
      'Catégories de dépenses, sous-catégories et budgets mensuels';

  @override
  String get incomeCategories => 'Catégories de revenus';

  @override
  String get incomeCategoriesSubtitle => 'Salaire, dividendes, freelance, etc.';

  @override
  String get incomeCategory => 'Catégorie de revenu';

  @override
  String get noIncomeCategoriesYet =>
      'Aucune catégorie de revenu pour l’instant.';

  @override
  String get newIncomeCategory => 'Nouvelle catégorie de revenu';

  @override
  String get incomeCategoryHint => 'ex. Salaire';

  @override
  String get createIncomeCategoriesFirst =>
      'Créez d’abord des catégories de revenus dans Plus.';

  @override
  String get deleteIncomeCategoryTitle => 'Supprimer la catégorie de revenu ?';

  @override
  String deleteIncomeCategoryBody(String name) {
    return 'Supprimer « $name » ? Les sources de revenu qui l’utilisent doivent d’abord être retirées.';
  }

  @override
  String get uncategorized => 'Sans catégorie';

  @override
  String get noCategoriesYet => 'Aucune catégorie pour le moment.';

  @override
  String get noSubcategories => 'Aucune sous-catégorie';

  @override
  String get newCategory => 'Nouvelle catégorie';

  @override
  String get newSubcategory => 'Nouvelle sous-catégorie';

  @override
  String get setBudget => 'Définir le budget';

  @override
  String setBudgetTitle(String name) {
    return 'Budget pour $name';
  }

  @override
  String get setBudgetHelp =>
      'Plafond mensuel pour cette catégorie. Le montant non dépensé est reporté au mois suivant.';

  @override
  String get monthlyBudget => 'Budget mensuel';

  @override
  String get noBudgetSet => 'Pas de budget mensuel';

  @override
  String get clearBudget => 'Effacer le budget';

  @override
  String budgetCap(String amount) {
    return 'Budget $amount';
  }

  @override
  String budgetWithRollover(String amount, String rollover) {
    return 'Budget $amount (dont $rollover reporté)';
  }

  @override
  String budgetRemaining(String amount) {
    return '$amount restant';
  }

  @override
  String overBudget(String amount) {
    return '$amount dépassé';
  }

  @override
  String get add => 'Ajouter';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get undo => 'Annuler';

  @override
  String categoryDeleted(String name) {
    return '« $name » supprimée';
  }

  @override
  String itemDeleted(String name) {
    return '« $name » supprimé(e)';
  }

  @override
  String get contributionDeleted => 'Contribution supprimée';

  @override
  String couldNotDeleteCategory(String error) {
    return 'Impossible de supprimer la catégorie : $error';
  }

  @override
  String couldNotDelete(String error) {
    return 'Impossible de supprimer : $error';
  }

  @override
  String get deleteCategoryTitle => 'Supprimer la catégorie ?';

  @override
  String deleteCategoryBody(String name) {
    return 'Supprimer « $name » ? Les dépenses associées doivent d\'abord être retirées.';
  }

  @override
  String get account => 'Compte';

  @override
  String get settings => 'Paramètres';

  @override
  String get budgetRolloverUsesActuals =>
      'Reporter les budgets selon les dépenses réelles';

  @override
  String get budgetRolloverUsesActualsHelp =>
      'Les enveloppes non dépensées utilisent les dépenses enregistrées. Désactiver pour reporter selon le plan.';

  @override
  String get settingsSubtitle => 'Langue et devise';

  @override
  String get language => 'Langue';

  @override
  String get currency => 'Devise';

  @override
  String get systemDefault => 'Par défaut du système';

  @override
  String get cadenceWeekly => 'Hebdomadaire';

  @override
  String get cadenceBiweekly => 'Toutes les deux semaines';

  @override
  String get cadenceMonthly => 'Mensuel';

  @override
  String get cadenceQuarterly => 'Trimestriel';

  @override
  String get cadenceYearly => 'Annuel';

  @override
  String get cadenceOneTime => 'Ponctuel';

  @override
  String get perMonth => '/mois';

  @override
  String errorGeneric(String error) {
    return 'Erreur : $error';
  }

  @override
  String get categoryHintTop => 'ex. Charges';

  @override
  String get categoryHintChild => 'ex. Électricité';

  @override
  String get previousMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String get timeSensitive => 'Urgent';

  @override
  String get timeSensitiveHelp => 'Me rappeler avant l’échéance';

  @override
  String get notifyDaysBefore => 'Me rappeler';

  @override
  String notifyDaysOption(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours avant',
      one: '1 jour avant',
      zero: 'Le jour de l’échéance',
    );
    return '$_temp0';
  }

  @override
  String get dueDayOfMonth => 'Jour d’échéance du mois';

  @override
  String dueDayOption(int day) {
    return 'Jour $day';
  }

  @override
  String get pickReminderAnchor => 'Choisir la première échéance';

  @override
  String reminderAnchorDate(String date) {
    return 'La série commence le $date';
  }

  @override
  String get reminderNeedsAnchorDate =>
      'Choisissez une date de début pour les rappels hebdo/bihebdo.';

  @override
  String get dueSoon => 'À venir';

  @override
  String get dueToday => 'Échéance aujourd’hui';

  @override
  String dueInDays(int days, String date) {
    return 'Échéance dans $days jours · $date';
  }

  @override
  String get allowNotifications => 'Autoriser les notifications';

  @override
  String get allowNotificationsHelp =>
      'Nécessaire pour les rappels de paiement sur cet appareil';

  @override
  String get notificationsUnsupported =>
      'Les rappels locaux ne sont pas disponibles sur cette plateforme.';

  @override
  String get notificationsEnabled =>
      'Notifications activées. Les rappels seront planifiés.';

  @override
  String get notificationsDenied =>
      'L’autorisation de notification a été refusée.';

  @override
  String get savings => 'Épargne';

  @override
  String get savingsSubtitle =>
      'Objectifs, contributions enregistrées et progression';

  @override
  String get savingsPlanned => 'Épargne (prévue)';

  @override
  String get addSavingGoal => 'Ajouter un objectif d’épargne';

  @override
  String get editSavingGoal => 'Modifier l’objectif';

  @override
  String get addSavingGoalHint =>
      'Mettez de l’argent de côté régulièrement pour un objectif.';

  @override
  String get savingPeriodicAmount => 'Montant par période';

  @override
  String get savingTargetAmountOptional => 'Montant cible (facultatif)';

  @override
  String get savingTargetDateOptional => 'Date cible (facultatif)';

  @override
  String get savingTargetDateHelp =>
      'Les contributions prévues s’arrêtent après ce mois.';

  @override
  String savingGoalTarget(String amount) {
    return 'Cible $amount';
  }

  @override
  String get logContribution => 'Enregistrer une contribution';

  @override
  String get editContribution => 'Modifier la contribution';

  @override
  String get logContributionHint =>
      'Enregistrez l’argent mis de côté pour cet objectif.';

  @override
  String get contributedOn => 'Date de contribution';

  @override
  String savingProgress(String contributed, String target, int percent) {
    return '$contributed sur $target · $percent%';
  }

  @override
  String savingContributed(String amount) {
    return 'Contribué $amount';
  }

  @override
  String savingMoreContributions(int count) {
    return '+$count de plus';
  }

  @override
  String get actualSpend => 'Dépenses réelles';

  @override
  String get actualSpendSubtitle =>
      'Enregistrer les dépenses réelles par rapport au plan';

  @override
  String get actualVsPlanned => 'Réel vs prévu';

  @override
  String get actualVsPlannedSubtitle =>
      'Comparer les dépenses enregistrées au plan du mois';

  @override
  String get plannedExpenses => 'Dépenses prévues';

  @override
  String get spendVariance => 'Vs plan';

  @override
  String get actualRemaining => 'Reste après dépenses réelles';

  @override
  String get logSpend => 'Enregistrer une dépense';

  @override
  String get editSpend => 'Modifier la dépense';

  @override
  String get logSpendHint =>
      'Enregistrez ce que vous avez vraiment dépensé ce mois-ci.';

  @override
  String logSpendFor(String name) {
    return 'Pour $name';
  }

  @override
  String get spendEntry => 'Dépense';

  @override
  String get spentOn => 'Date de dépense';

  @override
  String get linkPlannedExpenseOptional =>
      'Lier une dépense prévue (facultatif)';

  @override
  String get noLinkedExpense => 'Aucune (ponctuelle)';

  @override
  String plannedVsActual(String planned, String actual) {
    return 'Prévu $planned · Réel $actual';
  }

  @override
  String get markAsPaid => 'Marquer comme payé';

  @override
  String markedAsPaid(String name) {
    return '$name marqué comme payé';
  }

  @override
  String get spendPending => 'En attente de sync';

  @override
  String spendSyncFailed(String error) {
    return 'Impossible de synchroniser la dépense : $error';
  }

  @override
  String get exportCsv => 'Exporter en CSV';

  @override
  String get exportCsvSubtitle =>
      'Télécharger les dépenses réelles pour impôts ou tableurs';

  @override
  String get exportCsvHelp =>
      'Exporte les dépenses enregistrées pour un mois ou une année en fichier CSV.';

  @override
  String get exportMonth => 'Mois';

  @override
  String get exportYear => 'Année';

  @override
  String get exportDownload => 'Télécharger';

  @override
  String get exportStillLoading =>
      'Les données se chargent encore. Réessayez dans un instant.';

  @override
  String exportCsvSubject(String period) {
    return 'Export dépenses Budget — $period';
  }

  @override
  String get searchSpendHint => 'Rechercher une dépense';

  @override
  String get searchExpensesHint => 'Rechercher une dépense prévue';

  @override
  String get noSearchResults => 'Aucun résultat';

  @override
  String get theme => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get backupData => 'Sauvegarde';

  @override
  String get backupDataSubtitle =>
      'Partager une copie JSON de toutes vos données';

  @override
  String get backupShareSubject => 'Sauvegarde Budget';

  @override
  String get backupSuccess => 'Sauvegarde prête à partager';

  @override
  String get backupInProgress => 'Préparation de la sauvegarde…';

  @override
  String get restoreData => 'Restaurer';

  @override
  String get restoreDataSubtitle =>
      'Fusionner un JSON de sauvegarde dans ce compte par id';

  @override
  String get restoreConfirm =>
      'La sauvegarde sera fusionnée dans le compte connecté (upsert par id). Les lignes absentes du fichier sont conservées. En cas de coupure réseau, un nouvel essai est sûr. Continuer ?';

  @override
  String get restoreSuccess => 'Sauvegarde restaurée';

  @override
  String get appLockTitle => 'Verrouillage';

  @override
  String get appLockSubtitle => 'Saisissez votre code PIN pour continuer';

  @override
  String get appLockSettingsHelp =>
      'Exiger un PIN ou la biométrie au retour dans l\'app';

  @override
  String get appLockPinLabel => 'PIN';

  @override
  String get appLockPinConfirm => 'Confirmer le PIN';

  @override
  String get appLockPinToDisable => 'PIN actuel';

  @override
  String get appLockPinInvalid => 'Le PIN doit contenir 4 à 8 chiffres';

  @override
  String get appLockPinMismatch => 'Les PIN ne correspondent pas';

  @override
  String get appLockWrongPin => 'PIN incorrect';

  @override
  String get appLockUnlock => 'Déverrouiller';

  @override
  String get appLockUseBiometric => 'Utiliser la biométrie';

  @override
  String get appLockBiometricReason => 'Déverrouiller Budget';

  @override
  String get appLockEnableBiometric => 'Autoriser la biométrie';

  @override
  String get appLockEnable => 'Activer le verrouillage';

  @override
  String get appLockDisable => 'Désactiver le verrouillage';

  @override
  String get appLockEnabled => 'Verrouillage activé';

  @override
  String get appLockDisabled => 'Verrouillage désactivé';

  @override
  String get receipt => 'Reçu';

  @override
  String get receiptAttached => 'Reçu joint';

  @override
  String get scanReceipt => 'Scanner le reçu';

  @override
  String get chooseReceipt => 'Choisir une photo';

  @override
  String get removeReceipt => 'Supprimer le reçu';

  @override
  String receiptAmountDetected(String amount) {
    return 'Montant détecté : $amount';
  }

  @override
  String get receiptAmountNotFound => 'Reçu enregistré — saisissez le montant';

  @override
  String receiptScanFailed(String error) {
    return 'Impossible de lire le reçu : $error';
  }

  @override
  String get premium => 'Premium';

  @override
  String get premiumChecking => 'Vérification du statut Premium…';

  @override
  String get premiumActive => 'Premium est actif';

  @override
  String get premiumFree =>
      'Offre gratuite — la synchro bancaire nécessite Premium';

  @override
  String premiumUntil(String date) {
    return 'Premium jusqu’au $date';
  }

  @override
  String get upgradeToPremium => 'Passer à Premium';

  @override
  String get manageSubscription => 'Gérer l’abonnement';

  @override
  String get refreshEntitlement => 'Actualiser l’accès';

  @override
  String get entitlementRefreshed => 'Statut Premium mis à jour';

  @override
  String get premiumCheckoutOpened =>
      'Terminez le paiement dans le navigateur, puis actualisez l’accès.';

  @override
  String get premiumPortalOpened =>
      'Gérez la facturation dans le navigateur, puis actualisez l’accès.';

  @override
  String get premiumCheckoutOpenFailed => 'Impossible d’ouvrir le navigateur.';

  @override
  String get premiumRequiredForBank => 'Connectez une banque avec Premium.';

  @override
  String get premiumFunctionNotConfigured =>
      'Configurez NEON_FUNCTION_URL via --dart-define.';

  @override
  String get bankSync => 'Synchro bancaire';

  @override
  String get bankSyncSubtitle =>
      'Connecter des comptes, synchroniser les opérations et revoir les suggestions';

  @override
  String get connectBank => 'Connecter une banque';

  @override
  String get linkedAccounts => 'Comptes liés';

  @override
  String get noLinkedAccounts => 'Aucun compte bancaire lié pour le moment.';

  @override
  String get syncBank => 'Synchroniser';

  @override
  String get bankSyncDone => 'Opérations bancaires synchronisées';

  @override
  String get reviewInbox => 'Boîte de revue';

  @override
  String get reviewInboxSubtitle =>
      'Confirmer les dépenses importées avant enregistrement';

  @override
  String reviewInboxCount(int count) {
    return '$count à revoir';
  }

  @override
  String get inboxEmpty => 'Aucune opération en attente de revue.';

  @override
  String get confirmTransaction => 'Confirmer';

  @override
  String get ignoreTransaction => 'Ignorer';

  @override
  String get changeCategory => 'Changer de catégorie';

  @override
  String get suggestedCategory => 'Catégorie suggérée';

  @override
  String get noSuggestedCategory =>
      'Aucune catégorie suggérée — choisissez-en une pour confirmer';

  @override
  String get bankCreditStaysInInbox =>
      'Les revenus restent dans la boîte et ne sont pas enregistrés comme dépenses.';

  @override
  String get chooseBank => 'Choisir une banque';

  @override
  String get bankCountry => 'Pays';

  @override
  String get bankConnectOpened =>
      'Terminez la connexion bancaire dans le navigateur, puis revenez ici.';

  @override
  String get noInstitutions => 'Aucune banque trouvée pour ce pays.';

  @override
  String consentExpires(String date) {
    return 'Le consentement expire le $date';
  }

  @override
  String get bankAccount => 'Compte';

  @override
  String get transactionConfirmed => 'Enregistré dans les dépenses réelles';

  @override
  String get transactionIgnored => 'Opération ignorée';

  @override
  String get pickCategoryToConfirm =>
      'Choisissez une catégorie avant de confirmer.';
}
