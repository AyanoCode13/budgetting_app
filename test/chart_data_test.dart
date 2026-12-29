import 'package:budget_planner/domain/chart_data.dart';
import 'package:budget_planner/domain/models/cadence.dart';
import 'package:budget_planner/domain/models/category.dart';
import 'package:budget_planner/domain/models/expense.dart';
import 'package:budget_planner/domain/models/income_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('buildSpendTrend returns 6 months ending at selected month', () {
    final points = buildSpendTrend(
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
          name: 'Food',
          amount: 400,
          cadence: Cadence.monthly,
        ),
      ],
      categories: const [
        BudgetCategory(
          id: 'groc',
          userId: 'u1',
          name: 'Groceries',
          sortOrder: 0,
        ),
      ],
      endMonth: DateTime(2026, 6),
    );

    expect(points.length, 6);
    expect(points.first.month, DateTime(2026, 1));
    expect(points.last.month, DateTime(2026, 6));
    expect(points.last.income, 3000);
    expect(points.last.expenses, 400);
    expect(points.last.actualExpenses, 0);
    expect(points.last.remaining, 2600);
  });
}
