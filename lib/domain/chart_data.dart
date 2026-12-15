import 'budget_math.dart';
import 'models/budget_summary.dart';
import 'models/category.dart';
import 'models/expense.dart';
import 'models/income_source.dart';
import 'models/saving_goal.dart';
import 'models/spend_transaction.dart';

class MonthTrendPoint {
  const MonthTrendPoint({
    required this.month,
    required this.income,
    required this.expenses,
    required this.actualExpenses,
    required this.remaining,
  });

  final DateTime month;
  final double income;
  final double expenses;
  final double actualExpenses;
  final double remaining;
}

/// Last [monthCount] months ending at [endMonth] (inclusive).
List<MonthTrendPoint> buildSpendTrend({
  required List<IncomeSource> incomes,
  required List<Expense> expenses,
  required List<BudgetCategory> categories,
  required DateTime endMonth,
  List<SavingGoal> savingGoals = const [],
  List<SpendTransaction> transactions = const [],
  bool rolloverUsesActuals = true,
  int monthCount = 6,
}) {
  final end = monthStart(endMonth);
  final points = <MonthTrendPoint>[];
  for (var i = monthCount - 1; i >= 0; i--) {
    final month = DateTime(end.year, end.month - i);
    final summary = buildBudgetSummary(
      incomes: incomes,
      expenses: expenses,
      categories: categories,
      savingGoals: savingGoals,
      transactions: transactions,
      rolloverUsesActuals: rolloverUsesActuals,
      month: month,
    );
    points.add(
      MonthTrendPoint(
        month: summary.month,
        income: summary.totalIncome,
        expenses: summary.totalExpenses,
        actualExpenses: summary.totalActualExpenses,
        remaining: summary.remaining,
      ),
    );
  }
  return points;
}

/// Categories with spend > 0, largest first (for charts).
List<CategoryBreakdown> chartCategorySlices(BudgetSummary summary) {
  return summary.categoryBreakdown
      .where((c) => c.amount > 0 || c.actualAmount > 0)
      .toList()
    ..sort((a, b) {
      final byActual = b.actualAmount.compareTo(a.actualAmount);
      if (byActual != 0) return byActual;
      return b.amount.compareTo(a.amount);
    });
}
