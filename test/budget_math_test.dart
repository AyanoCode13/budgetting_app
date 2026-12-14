import 'package:budgeting_app/domain/budget_math.dart';
import 'package:budgeting_app/domain/models/cadence.dart';
import 'package:budgeting_app/domain/models/category.dart';
import 'package:budgeting_app/domain/models/expense.dart';
import 'package:budgeting_app/domain/models/income_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('monthlyEquivalent', () {
    test('weekly converts correctly', () {
      expect(monthlyEquivalent(100, Cadence.weekly), closeTo(100 * 52 / 12, 0.001));
    });

    test('biweekly converts correctly', () {
      expect(monthlyEquivalent(200, Cadence.biweekly), closeTo(200 * 26 / 12, 0.001));
    });

    test('monthly stays the same', () {
      expect(monthlyEquivalent(3500, Cadence.monthly), 3500);
    });

    test('quarterly divides by 3', () {
      expect(monthlyEquivalent(900, Cadence.quarterly), 300);
    });

    test('yearly divides by 12', () {
      expect(monthlyEquivalent(1200, Cadence.yearly), 100);
    });

    test('one-time is zero in monthly equivalent helper', () {
      expect(monthlyEquivalent(500, Cadence.oneTime), 0);
    });
  });

  group('buildBudgetSummary', () {
    final month = DateTime(2026, 3, 1);
    final categories = [
      const BudgetCategory(
        id: 'util',
        userId: 'u1',
        name: 'Utilities',
        sortOrder: 0,
      ),
      const BudgetCategory(
        id: 'elec',
        userId: 'u1',
        name: 'Electricity',
        sortOrder: 0,
        parentId: 'util',
      ),
      const BudgetCategory(
        id: 'groc',
        userId: 'u1',
        name: 'Groceries',
        sortOrder: 1,
      ),
    ];

    test('normalizes income and expenses and rolls up subcategories', () {
      final summary = buildBudgetSummary(
        incomes: [
          const IncomeSource(
            id: 'i1',
            userId: 'u1',
            name: 'Salary',
            amount: 5000,
            cadence: Cadence.monthly,
          ),
        ],
        expenses: [
          const Expense(
            id: 'e1',
            userId: 'u1',
            categoryId: 'elec',
            name: 'Power',
            amount: 1200,
            cadence: Cadence.yearly,
          ),
          const Expense(
            id: 'e2',
            userId: 'u1',
            categoryId: 'groc',
            name: 'Food',
            amount: 400,
            cadence: Cadence.monthly,
          ),
        ],
        categories: categories,
        month: month,
      );

      expect(summary.totalIncome, 5000);
      expect(summary.totalExpenses, closeTo(500, 0.001));
      expect(summary.remaining, closeTo(4500, 0.001));
      expect(summary.categoryBreakdown.length, 2);
      expect(summary.categoryBreakdown.first.name, 'Groceries');
      expect(summary.categoryBreakdown.first.amount, 400);
      expect(summary.categoryBreakdown.last.name, 'Utilities');
      expect(summary.categoryBreakdown.last.amount, closeTo(100, 0.001));
    });

    test('one-time expense only counts in its month', () {
      final inMonth = buildBudgetSummary(
        incomes: const [],
        expenses: [
          Expense(
            id: 'e1',
            userId: 'u1',
            categoryId: 'groc',
            name: 'Laptop',
            amount: 1000,
            cadence: Cadence.oneTime,
            occursOn: DateTime(2026, 3, 10),
          ),
        ],
        categories: categories,
        month: month,
      );
      final otherMonth = buildBudgetSummary(
        incomes: const [],
        expenses: [
          Expense(
            id: 'e1',
            userId: 'u1',
            categoryId: 'groc',
            name: 'Laptop',
            amount: 1000,
            cadence: Cadence.oneTime,
            occursOn: DateTime(2026, 3, 10),
          ),
        ],
        categories: categories,
        month: DateTime(2026, 4),
      );

      expect(inMonth.totalExpenses, 1000);
      expect(otherMonth.totalExpenses, 0);
    });
  });
}
