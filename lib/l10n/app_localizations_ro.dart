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
  String get categories => 'Categorii';

  @override
  String get categoriesSubtitle => 'Gestionează categorii și subcategorii';

  @override
  String get noCategoriesYet => 'Nicio categorie încă.';

  @override
  String get noSubcategories => 'Nicio subcategorie';

  @override
  String get newCategory => 'Categorie nouă';

  @override
  String get newSubcategory => 'Subcategorie nouă';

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
}
