import 'package:budget_planner/domain/csv_export.dart';
import 'package:budget_planner/domain/models/cadence.dart';
import 'package:budget_planner/domain/models/category.dart';
import 'package:budget_planner/domain/models/expense.dart';
import 'package:budget_planner/domain/models/spend_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('spendForExportPeriod', () {
    final txs = [
      SpendTransaction(
        id: '1',
        userId: 'u',
        categoryId: 'c',
        amount: 10,
        spentOn: DateTime(2026, 3, 5),
      ),
      SpendTransaction(
        id: '2',
        userId: 'u',
        categoryId: 'c',
        amount: 20,
        spentOn: DateTime(2026, 4, 1),
      ),
      SpendTransaction(
        id: '3',
        userId: 'u',
        categoryId: 'c',
        amount: 30,
        spentOn: DateTime(2025, 12, 31),
      ),
    ];

    test('filters by month', () {
      final result = spendForExportPeriod(
        txs,
        ExportPeriodKind.month,
        DateTime(2026, 4),
      );
      expect(result.map((t) => t.id), ['2']);
    });

    test('filters by year', () {
      final result = spendForExportPeriod(
        txs,
        ExportPeriodKind.year,
        DateTime(2026),
      );
      expect(result.map((t) => t.id), ['1', '2']);
    });
  });

  group('buildSpendCsv', () {
    test('escapes commas and quotes', () {
      final csv = buildSpendCsv(
        transactions: [
          SpendTransaction(
            id: '1',
            userId: 'u',
            categoryId: 'sub',
            amount: 12.5,
            spentOn: DateTime(2026, 4, 2),
            expenseId: 'e1',
            notes: 'Lunch, "fancy"',
          ),
        ],
        categoriesById: {
          'top': const BudgetCategory(
            id: 'top',
            userId: 'u',
            name: 'Food',
            sortOrder: 0,
          ),
          'sub': const BudgetCategory(
            id: 'sub',
            userId: 'u',
            name: 'Dining',
            sortOrder: 1,
            parentId: 'top',
          ),
        },
        expensesById: {
          'e1': Expense(
            id: 'e1',
            userId: 'u',
            categoryId: 'sub',
            name: 'Cafe',
            amount: 12.5,
            cadence: Cadence.monthly,
          ),
        },
      );

      expect(
        csv,
        'date,amount,category,linked_expense,notes\n'
        '2026-04-02,12.50,Food > Dining,Cafe,"Lunch, ""fancy"""\n',
      );
    });
  });
}
