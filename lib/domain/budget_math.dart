import 'models/cadence.dart';
import 'models/category.dart';
import 'models/expense.dart';
import 'models/income_source.dart';
import 'models/budget_summary.dart';

/// Converts a recurring amount into its monthly equivalent.
double monthlyEquivalent(double amount, Cadence cadence) {
  return switch (cadence) {
    Cadence.weekly => amount * 52 / 12,
    Cadence.biweekly => amount * 26 / 12,
    Cadence.monthly => amount,
    Cadence.quarterly => amount / 3,
    Cadence.yearly => amount / 12,
    Cadence.oneTime => 0,
  };
}

bool occursInMonth(DateTime? occursOn, DateTime month) {
  if (occursOn == null) return false;
  return occursOn.year == month.year && occursOn.month == month.month;
}

double incomeForMonth(IncomeSource source, DateTime month) {
  if (source.cadence == Cadence.oneTime) {
    return occursInMonth(source.startsOn, month) ? source.amount : 0;
  }
  if (source.startsOn != null) {
    final start = DateTime(source.startsOn!.year, source.startsOn!.month);
    final target = DateTime(month.year, month.month);
    if (target.isBefore(start)) return 0;
  }
  return monthlyEquivalent(source.amount, source.cadence);
}

double expenseForMonth(Expense expense, DateTime month) {
  if (expense.cadence == Cadence.oneTime) {
    return occursInMonth(expense.occursOn, month) ? expense.amount : 0;
  }
  return monthlyEquivalent(expense.amount, expense.cadence);
}

BudgetSummary buildBudgetSummary({
  required List<IncomeSource> incomes,
  required List<Expense> expenses,
  required List<BudgetCategory> categories,
  required DateTime month,
}) {
  final totalIncome =
      incomes.fold<double>(0, (sum, i) => sum + incomeForMonth(i, month));
  final totalExpenses =
      expenses.fold<double>(0, (sum, e) => sum + expenseForMonth(e, month));

  final byId = {for (final c in categories) c.id: c};
  final Map<String, double> topLevelTotals = {};

  for (final expense in expenses) {
    final amount = expenseForMonth(expense, month);
    if (amount == 0) continue;
    final category = byId[expense.categoryId];
    if (category == null) continue;
    final topId = category.parentId ?? category.id;
    topLevelTotals.update(topId, (v) => v + amount, ifAbsent: () => amount);
  }

  final breakdown = topLevelTotals.entries.map((e) {
    final cat = byId[e.key];
    return CategoryBreakdown(
      categoryId: e.key,
      name: cat?.name ?? 'Other',
      amount: e.value,
    );
  }).toList()
    ..sort((a, b) => b.amount.compareTo(a.amount));

  return BudgetSummary(
    month: DateTime(month.year, month.month),
    totalIncome: totalIncome,
    totalExpenses: totalExpenses,
    remaining: totalIncome - totalExpenses,
    categoryBreakdown: breakdown,
  );
}
