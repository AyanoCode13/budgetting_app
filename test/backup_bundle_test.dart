import 'package:budgeting_app/domain/backup/backup_bundle.dart';
import 'package:budgeting_app/domain/models/cadence.dart';
import 'package:budgeting_app/domain/models/category.dart';
import 'package:budgeting_app/domain/models/expense.dart';
import 'package:budgeting_app/domain/models/income_category.dart';
import 'package:budgeting_app/domain/models/income_source.dart';
import 'package:budgeting_app/domain/models/saving_contribution.dart';
import 'package:budgeting_app/domain/models/saving_goal.dart';
import 'package:budgeting_app/domain/models/spend_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sample = BackupBundle(
    exportedAt: DateTime.utc(2026, 4, 15, 10),
    settings: const BackupSettingsSnapshot(
      languageCode: 'en',
      currencyCode: 'EUR',
      themeMode: 'dark',
      budgetRolloverUsesActuals: true,
    ),
    incomeCategories: const [
      IncomeCategory(id: 'ic1', userId: 'u', name: 'Salary', sortOrder: 0),
    ],
    categories: const [
      BudgetCategory(
        id: 'c-child',
        userId: 'u',
        name: 'Dining',
        sortOrder: 1,
        parentId: 'c-top',
        iconKey: 'food',
      ),
      BudgetCategory(id: 'c-top', userId: 'u', name: 'Food', sortOrder: 0),
    ],
    incomes: [
      IncomeSource(
        id: 'i1',
        userId: 'u',
        name: 'Job',
        amount: 3000,
        cadence: Cadence.monthly,
        categoryId: 'ic1',
      ),
    ],
    expenses: [
      Expense(
        id: 'e1',
        userId: 'u',
        categoryId: 'c-child',
        name: 'Lunch',
        amount: 12,
        cadence: Cadence.weekly,
        goalAmount: 12000,
      ),
    ],
    spendTransactions: [
      SpendTransaction(
        id: 's1',
        userId: 'u',
        categoryId: 'c-child',
        amount: 12,
        spentOn: DateTime(2026, 4, 1),
        expenseId: 'e1',
      ),
    ],
    savingGoals: [
      SavingGoal(
        id: 'g1',
        userId: 'u',
        name: 'Trip',
        periodicAmount: 100,
        cadence: Cadence.monthly,
        targetAmount: 1000,
      ),
    ],
    savingContributions: [
      SavingContribution(
        id: 'sc1',
        userId: 'u',
        goalId: 'g1',
        amount: 100,
        contributedOn: DateTime(2026, 4, 1),
      ),
    ],
  );

  test('round-trips encode/decode', () {
    final decoded = BackupBundle.decode(sample.encodePretty());
    expect(decoded.version, backupFormatVersion);
    expect(decoded.settings.themeMode, 'dark');
    expect(decoded.incomeCategories.single.name, 'Salary');
    expect(decoded.categories.length, 2);
    expect(
      decoded.categories.firstWhere((c) => c.id == 'c-child').iconKey,
      'food',
    );
    expect(decoded.incomes.single.name, 'Job');
    expect(decoded.expenses.single.name, 'Lunch');
    expect(decoded.expenses.single.goalAmount, 12000);
    expect(decoded.spendTransactions.single.amount, 12);
    expect(decoded.savingGoals.single.name, 'Trip');
    expect(decoded.savingContributions.single.goalId, 'g1');
  });

  test('rejects wrong format', () {
    expect(
      () => BackupBundle.decode(
        '{"format":"other","version":1,"exportedAt":"2026-01-01T00:00:00Z","settings":{}}',
      ),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test('rejects wrong version', () {
    expect(
      () => BackupBundle.decode(
        '{"format":"$backupFormatId","version":99,"exportedAt":"2026-01-01T00:00:00Z","settings":{}}',
      ),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test('categoriesParentsFirst puts tops before children', () {
    final ordered = categoriesParentsFirst(sample.categories);
    expect(ordered.first.id, 'c-top');
    expect(ordered.last.id, 'c-child');
  });
}
