import '../../domain/backup/backup_bundle.dart';
import '../../domain/models/spend_transaction.dart';
import '../export/csv_file_exporter.dart';
import '../repositories/category_repository.dart';
import '../repositories/expense_repository.dart';
import '../repositories/income_category_repository.dart';
import '../repositories/income_repository.dart';
import '../repositories/saving_contribution_repository.dart';
import '../repositories/saving_goal_repository.dart';
import '../repositories/spend_transaction_repository.dart';
import '../settings/settings_repository.dart';
import 'backup_repository.dart';

class BackupService {
  BackupService({
    required IncomeCategoryRepository incomeCategories,
    required CategoryRepository categories,
    required IncomeRepository incomes,
    required ExpenseRepository expenses,
    required SpendTransactionRepository spend,
    required SavingGoalRepository savingGoals,
    required SavingContributionRepository savingContributions,
    required SettingsRepository settings,
    required BackupRepository backupRepository,
    CsvFileExporter? exporter,
  })  : _incomeCategories = incomeCategories,
        _categories = categories,
        _incomes = incomes,
        _expenses = expenses,
        _spend = spend,
        _savingGoals = savingGoals,
        _savingContributions = savingContributions,
        _settings = settings,
        _backupRepository = backupRepository,
        _exporter = exporter ?? CsvFileExporter();

  final IncomeCategoryRepository _incomeCategories;
  final CategoryRepository _categories;
  final IncomeRepository _incomes;
  final ExpenseRepository _expenses;
  final SpendTransactionRepository _spend;
  final SavingGoalRepository _savingGoals;
  final SavingContributionRepository _savingContributions;
  final SettingsRepository _settings;
  final BackupRepository _backupRepository;
  final CsvFileExporter _exporter;

  Future<BackupBundle> buildBundle({
    List<SpendTransaction>? spendOverride,
  }) async {
    final incomeCategories = await _incomeCategories.list();
    final categories = await _categories.list();
    final incomes = await _incomes.list();
    final expenses = await _expenses.list();
    final spend = spendOverride ?? await _spend.list();
    final savingGoals = await _savingGoals.list();
    final savingContributions = await _savingContributions.list();

    return BackupBundle(
      exportedAt: DateTime.now().toUtc(),
      settings: BackupSettingsSnapshot(
        languageCode: _settings.readLanguageCode(),
        currencyCode: _settings.readCurrencyCode(),
        themeMode: _settings.readThemeMode(),
        budgetRolloverUsesActuals: _settings.readBudgetRolloverUsesActuals(),
      ),
      incomeCategories: incomeCategories,
      categories: categories,
      incomes: incomes,
      expenses: expenses,
      spendTransactions: spend,
      savingGoals: savingGoals,
      savingContributions: savingContributions,
    );
  }

  Future<void> exportAndShare({
    List<SpendTransaction>? spendOverride,
    String? subject,
  }) async {
    final bundle = await buildBundle(spendOverride: spendOverride);
    final stamp = bundle.exportedAt.toIso8601String().substring(0, 10);
    await _exporter.shareJson(
      json: bundle.encodePretty(),
      fileStem: 'budget_backup_$stamp',
      subject: subject,
    );
  }

  Future<BackupBundle> parseBackup(String raw) =>
      Future.value(BackupBundle.decode(raw));

  Future<void> restore(BackupBundle bundle) async {
    await _backupRepository.restore(bundle);
    await _settings.saveLanguageCode(bundle.settings.languageCode);
    await _settings.saveCurrencyCode(bundle.settings.currencyCode);
    await _settings.saveThemeMode(bundle.settings.themeMode);
    await _settings.saveBudgetRolloverUsesActuals(
      bundle.settings.budgetRolloverUsesActuals,
    );
  }
}
