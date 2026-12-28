import 'package:budgeting_app/domain/budget_math.dart';
import 'package:budgeting_app/domain/models/cadence.dart';
import 'package:budgeting_app/domain/models/category.dart';
import 'package:budgeting_app/domain/models/expense.dart';
import 'package:budgeting_app/domain/models/income_source.dart';
import 'package:budgeting_app/domain/models/saving_contribution.dart';
import 'package:budgeting_app/domain/models/saving_goal.dart';
import 'package:budgeting_app/domain/models/spend_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('monthlyEquivalent', () {
    test('weekly converts correctly', () {
      expect(
        monthlyEquivalent(100, Cadence.weekly),
        closeTo(100 * 52 / 12, 0.001),
      );
    });

    test('biweekly converts correctly', () {
      expect(
        monthlyEquivalent(200, Cadence.biweekly),
        closeTo(200 * 26 / 12, 0.001),
      );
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
        monthlyBudget: 500,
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
        budgetLookbackStart: month,
        rolloverUsesActuals: false,
      );

      expect(summary.totalIncome, 5000);
      expect(summary.totalExpenses, closeTo(500, 0.001));
      expect(summary.totalSavings, 0);
      expect(summary.remaining, closeTo(4500, 0.001));
      expect(summary.categoryBreakdown.length, 2);
      expect(summary.categoryBreakdown.first.name, 'Groceries');
      expect(summary.categoryBreakdown.first.amount, 400);
      expect(summary.categoryBreakdown.first.budget, 500);
      expect(summary.categoryBreakdown.first.remaining, 100);
      expect(summary.categoryBreakdown.last.name, 'Utilities');
      expect(summary.categoryBreakdown.last.amount, closeTo(100, 0.001));
      expect(summary.categoryBreakdown.last.hasBudget, isFalse);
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
        budgetLookbackStart: month,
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
        budgetLookbackStart: month,
      );

      expect(inMonth.totalExpenses, 1000);
      expect(otherMonth.totalExpenses, 0);
    });

    test('unspent budget rolls into the next month', () {
      final april = DateTime(2026, 4, 1);
      final summary = buildBudgetSummary(
        incomes: const [],
        expenses: [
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
        month: april,
        budgetLookbackStart: month,
        rolloverUsesActuals: false,
      );

      final groceries = summary.categoryBreakdown.firstWhere(
        (c) => c.categoryId == 'groc',
      );

      // March: 500 - 400 = 100 unspent → April effective = 500 + 100 = 600
      expect(groceries.baseBudget, 500);
      expect(groceries.budget, 600);
      expect(groceries.rollover, 100);
      expect(groceries.amount, 400);
      expect(groceries.remaining, 200);
    });

    test('overspend does not create negative rollover', () {
      final cats = [
        const BudgetCategory(
          id: 'groc',
          userId: 'u1',
          name: 'Groceries',
          sortOrder: 0,
          monthlyBudget: 300,
        ),
      ];
      final april = DateTime(2026, 4, 1);
      final summary = buildBudgetSummary(
        incomes: const [],
        expenses: [
          const Expense(
            id: 'e2',
            userId: 'u1',
            categoryId: 'groc',
            name: 'Food',
            amount: 400,
            cadence: Cadence.monthly,
          ),
        ],
        categories: cats,
        month: april,
        budgetLookbackStart: month,
        rolloverUsesActuals: false,
      );

      final groceries = summary.categoryBreakdown.first;
      // March overspent → April starts fresh at base 300
      expect(groceries.budget, 300);
      expect(groceries.rollover, 0);
    });

    test('savings reduce left to spend via monthly equivalent', () {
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
        expenses: const [],
        categories: const [],
        savingGoals: [
          const SavingGoal(
            id: 's1',
            userId: 'u1',
            name: 'Emergency',
            periodicAmount: 100,
            cadence: Cadence.weekly,
          ),
        ],
        month: month,
        budgetLookbackStart: month,
      );

      expect(summary.totalIncome, 5000);
      expect(summary.totalSavings, closeTo(100 * 52 / 12, 0.001));
      expect(summary.remaining, closeTo(5000 - summary.totalSavings, 0.001));
    });

    test('savings stop after target date month', () {
      const goal = SavingGoal(
        id: 's1',
        userId: 'u1',
        name: 'Vacation',
        periodicAmount: 200,
        cadence: Cadence.monthly,
        targetDate: null,
      );
      final withDate = goal.copyWith(targetDate: DateTime(2026, 3, 15));

      final march = buildBudgetSummary(
        incomes: const [],
        expenses: const [],
        categories: const [],
        savingGoals: [withDate],
        month: DateTime(2026, 3),
      );
      final april = buildBudgetSummary(
        incomes: const [],
        expenses: const [],
        categories: const [],
        savingGoals: [withDate],
        month: DateTime(2026, 4),
      );

      expect(march.totalSavings, 200);
      expect(april.totalSavings, 0);
    });
  });

  group('savingForMonth', () {
    test('weekly contribution normalizes', () {
      const goal = SavingGoal(
        id: 's1',
        userId: 'u1',
        name: 'Fund',
        periodicAmount: 50,
        cadence: Cadence.weekly,
      );
      expect(
        savingForMonth(goal, DateTime(2026, 1)),
        closeTo(50 * 52 / 12, 0.001),
      );
    });
  });

  group('budget rollover from actuals', () {
    test('rolls unspent from logged spend, not the plan', () {
      final april = DateTime(2026, 4, 1);
      final summary = buildBudgetSummary(
        incomes: const [],
        expenses: [
          const Expense(
            id: 'e2',
            userId: 'u1',
            categoryId: 'groc',
            name: 'Food plan',
            amount: 400,
            cadence: Cadence.monthly,
          ),
        ],
        categories: [
          const BudgetCategory(
            id: 'groc',
            userId: 'u1',
            name: 'Groceries',
            sortOrder: 0,
            monthlyBudget: 500,
          ),
        ],
        transactions: [
          SpendTransaction(
            id: 't1',
            userId: 'u1',
            categoryId: 'groc',
            amount: 300,
            spentOn: DateTime(2026, 3, 10),
          ),
          SpendTransaction(
            id: 't2',
            userId: 'u1',
            categoryId: 'groc',
            amount: 250,
            spentOn: DateTime(2026, 4, 5),
          ),
        ],
        month: april,
        budgetLookbackStart: DateTime(2026, 3, 1),
        rolloverUsesActuals: true,
      );

      final groceries = summary.categoryBreakdown.single;
      // March actual 300 → 200 unspent → April budget 700; remaining vs April actual 250
      expect(groceries.budget, 700);
      expect(groceries.rollover, 200);
      expect(groceries.amount, 400);
      expect(groceries.actualAmount, 250);
      expect(groceries.remaining, 450);
    });

    test('with no logs, full base rolls forward each month', () {
      final april = DateTime(2026, 4, 1);
      final summary = buildBudgetSummary(
        incomes: const [],
        expenses: [
          const Expense(
            id: 'e2',
            userId: 'u1',
            categoryId: 'groc',
            name: 'Food plan',
            amount: 400,
            cadence: Cadence.monthly,
          ),
        ],
        categories: [
          const BudgetCategory(
            id: 'groc',
            userId: 'u1',
            name: 'Groceries',
            sortOrder: 0,
            monthlyBudget: 500,
          ),
        ],
        month: april,
        budgetLookbackStart: DateTime(2026, 3, 1),
        rolloverUsesActuals: true,
      );

      final groceries = summary.categoryBreakdown.single;
      // March actual 0 → 500 unspent → April 1000
      expect(groceries.budget, 1000);
      expect(groceries.rollover, 500);
      expect(groceries.remaining, 1000);
    });

    test('carries leftover into next month and resets category spend', () {
      final april = DateTime(2026, 4, 1);
      final summary = buildBudgetSummary(
        incomes: const [],
        expenses: const [],
        categories: [
          const BudgetCategory(
            id: 'groc',
            userId: 'u1',
            name: 'Groceries',
            sortOrder: 0,
            monthlyBudget: 500,
          ),
        ],
        transactions: [
          SpendTransaction(
            id: 't1',
            userId: 'u1',
            categoryId: 'groc',
            amount: 400,
            spentOn: DateTime(2026, 3, 10),
          ),
        ],
        month: april,
        rolloverUsesActuals: true,
      );

      final groceries = summary.categoryBreakdown.single;
      // March leftover 100 is added to April; April spend starts at 0.
      expect(groceries.baseBudget, 500);
      expect(groceries.rollover, 100);
      expect(groceries.budget, 600);
      expect(groceries.actualAmount, 0);
      expect(groceries.remaining, 600);
    });
  });

  group('saving progress', () {
    test('sums contributions and computes progress ratio', () {
      final contributions = [
        SavingContribution(
          id: 'c1',
          userId: 'u1',
          goalId: 'g1',
          amount: 100,
          contributedOn: DateTime(2026, 1, 5),
        ),
        SavingContribution(
          id: 'c2',
          userId: 'u1',
          goalId: 'g1',
          amount: 50,
          contributedOn: DateTime(2026, 2, 1),
        ),
        SavingContribution(
          id: 'c3',
          userId: 'u1',
          goalId: 'g2',
          amount: 999,
          contributedOn: DateTime(2026, 2, 1),
        ),
      ];

      expect(
        savingContributedTotal(goalId: 'g1', contributions: contributions),
        150,
      );
      expect(
        savingContributedInMonth(
          goalId: 'g1',
          contributions: contributions,
          month: DateTime(2026, 2),
        ),
        50,
      );
      expect(
        savingProgressRatio(contributed: 150, targetAmount: 500),
        closeTo(0.3, 0.0001),
      );
      expect(savingProgressRatio(contributed: 150, targetAmount: null), isNull);
      expect(savingProgressRatio(contributed: 150, targetAmount: 0), isNull);
    });

    test('savings expense progress uses linked spend against the goal', () {
      final transactions = [
        SpendTransaction(
          id: 's1',
          userId: 'u1',
          categoryId: 'c-savings',
          amount: 2000,
          spentOn: DateTime(2026, 3, 1),
          expenseId: 'e-pc',
        ),
        SpendTransaction(
          id: 's2',
          userId: 'u1',
          categoryId: 'c-savings',
          amount: 400,
          spentOn: DateTime(2026, 4, 1),
          expenseId: 'e-pc',
        ),
        SpendTransaction(
          id: 's3',
          userId: 'u1',
          categoryId: 'c-savings',
          amount: 400,
          spentOn: DateTime(2026, 4, 1),
          expenseId: 'e-tax',
        ),
      ];

      final saved = expenseSavedTotal(
        expenseId: 'e-pc',
        transactions: transactions,
      );
      expect(saved, 2400);
      expect(savingsCompletePercent(saved: saved, goalAmount: 12000), 20);
    });

    test('recognizes Savings categories and their children', () {
      const savings = BudgetCategory(
        id: 'c-savings',
        userId: 'u1',
        name: 'Savings',
        sortOrder: 0,
      );
      const pc = BudgetCategory(
        id: 'c-pc',
        userId: 'u1',
        name: 'PC',
        sortOrder: 1,
        parentId: 'c-savings',
      );
      const groceries = BudgetCategory(
        id: 'c-groc',
        userId: 'u1',
        name: 'Groceries',
        sortOrder: 2,
      );
      final byId = {savings.id: savings, pc.id: pc, groceries.id: groceries};
      expect(categoryIsSavings(savings, byId), isTrue);
      expect(categoryIsSavings(pc, byId), isTrue);
      expect(categoryIsSavings(groceries, byId), isFalse);
    });
  });

  group('actual vs planned', () {
    test('sums logged spend and variance against the plan', () {
      final summary = buildBudgetSummary(
        incomes: [
          const IncomeSource(
            id: 'i1',
            userId: 'u1',
            name: 'Salary',
            amount: 3000,
            cadence: Cadence.monthly,
          ),
        ],
        expenses: [
          const Expense(
            id: 'e1',
            userId: 'u1',
            categoryId: 'groc',
            name: 'Food plan',
            amount: 400,
            cadence: Cadence.monthly,
          ),
        ],
        categories: [
          const BudgetCategory(
            id: 'groc',
            userId: 'u1',
            name: 'Groceries',
            sortOrder: 0,
            monthlyBudget: 500,
          ),
        ],
        transactions: [
          SpendTransaction(
            id: 't1',
            userId: 'u1',
            categoryId: 'groc',
            amount: 120,
            spentOn: DateTime(2026, 3, 5),
            expenseId: 'e1',
          ),
          SpendTransaction(
            id: 't2',
            userId: 'u1',
            categoryId: 'groc',
            amount: 80,
            spentOn: DateTime(2026, 3, 12),
          ),
          SpendTransaction(
            id: 't3',
            userId: 'u1',
            categoryId: 'groc',
            amount: 50,
            spentOn: DateTime(2026, 2, 28),
          ),
        ],
        month: DateTime(2026, 3),
      );

      expect(summary.totalExpenses, 400);
      expect(summary.totalActualExpenses, 200);
      expect(summary.spendVariance, -200);
      expect(summary.remaining, 2600);
      expect(summary.actualRemaining, 2800);
      expect(summary.categoryBreakdown.single.amount, 400);
      expect(summary.categoryBreakdown.single.actualAmount, 200);
      expect(summary.categoryBreakdown.single.variance, -200);
    });
  });
}
