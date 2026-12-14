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
  String get home => 'Accueil';

  @override
  String get expenses => 'Dépenses';

  @override
  String get income => 'Revenus';

  @override
  String get more => 'Plus';

  @override
  String get thisMonth => 'Ce mois-ci';

  @override
  String get leftToSpend => 'Reste à dépenser';

  @override
  String get byCategory => 'Par catégorie';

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
  String get categories => 'Catégories';

  @override
  String get categoriesSubtitle => 'Gérer les catégories et sous-catégories';

  @override
  String get noCategoriesYet => 'Aucune catégorie pour le moment.';

  @override
  String get noSubcategories => 'Aucune sous-catégorie';

  @override
  String get newCategory => 'Nouvelle catégorie';

  @override
  String get newSubcategory => 'Nouvelle sous-catégorie';

  @override
  String get add => 'Ajouter';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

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
}
