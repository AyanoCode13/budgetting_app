import 'dart:math' as math;

import 'models/budget_summary.dart';
import 'models/cadence.dart';
import 'models/category.dart';
import 'models/expense.dart';
import 'models/income_source.dart';
import 'models/saving_contribution.dart';
import 'models/saving_goal.dart';
import 'models/spend_transaction.dart';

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

DateTime monthStart(DateTime month) => DateTime(month.year, month.month);

DateTime previousMonth(DateTime month) => DateTime(month.year, month.month - 1);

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

/// Monthly plan for a saving goal (0 after [SavingGoal.targetDate] month).
double savingForMonth(SavingGoal goal, DateTime month) {
  if (goal.targetDate != null) {
    final end = DateTime(goal.targetDate!.year, goal.targetDate!.month);
    final target = DateTime(month.year, month.month);
    if (target.isAfter(end)) return 0;
  }
  return monthlyEquivalent(goal.periodicAmount, goal.cadence);
}

/// Sum of logged contributions for a goal (all time).
double savingContributedTotal({
  required String goalId,
  required List<SavingContribution> contributions,
}) {
  return contributions.fold<double>(
    0,
    (sum, c) => sum + (c.goalId == goalId ? c.amount : 0),
  );
}

/// Logged contributions for a goal in a calendar month.
double savingContributedInMonth({
  required String goalId,
  required List<SavingContribution> contributions,
  required DateTime month,
}) {
  return contributions.fold<double>(0, (sum, c) {
    if (c.goalId != goalId) return sum;
    if (c.contributedOn.year != month.year ||
        c.contributedOn.month != month.month) {
      return sum;
    }
    return sum + c.amount;
  });
}

/// Progress toward target as 0..1+. Null when no target is set.
double? savingProgressRatio({
  required double contributed,
  required double? targetAmount,
}) {
  if (targetAmount == null || targetAmount <= 0) return null;
  return contributed / targetAmount;
}

/// Logged spend linked to a planned expense (all time).
double expenseSavedTotal({
  required String expenseId,
  required List<SpendTransaction> transactions,
}) {
  return transactions.fold<double>(
    0,
    (sum, tx) => sum + (tx.expenseId == expenseId ? tx.amount : 0),
  );
}

/// Whole-number percent complete toward a savings goal.
int? savingsCompletePercent({
  required double saved,
  required double? goalAmount,
}) {
  final ratio = savingProgressRatio(
    contributed: saved,
    targetAmount: goalAmount,
  );
  if (ratio == null) return null;
  return (ratio * 100).round().clamp(0, 999);
}

/// True when [category] is Savings, or a subcategory of Savings.
bool categoryIsSavings(
  BudgetCategory category,
  Map<String, BudgetCategory> byId,
) {
  if (_isSavingsCategory(category)) return true;
  final parentId = category.parentId;
  if (parentId == null) return false;
  final parent = byId[parentId];
  return parent != null && _isSavingsCategory(parent);
}

bool _isSavingsCategory(BudgetCategory category) {
  return category.iconKey == 'savings' ||
      category.name.trim().toLowerCase() == 'savings';
}

/// Planned spend for a top-level category (includes subcategory expenses).
double categorySpendForMonth({
  required String topCategoryId,
  required List<Expense> expenses,
  required Map<String, BudgetCategory> byId,
  required DateTime month,
}) {
  var total = 0.0;
  for (final expense in expenses) {
    final amount = expenseForMonth(expense, month);
    if (amount == 0) continue;
    final category = byId[expense.categoryId];
    if (category == null) continue;
    final topId = category.parentId ?? category.id;
    if (topId == topCategoryId) total += amount;
  }
  return total;
}

bool spentInMonth(DateTime spentOn, DateTime month) =>
    spentOn.year == month.year && spentOn.month == month.month;

/// Actual spend logged in [month] for a top-level category (incl. subs).
double categoryActualSpendForMonth({
  required String topCategoryId,
  required List<SpendTransaction> transactions,
  required Map<String, BudgetCategory> byId,
  required DateTime month,
}) {
  var total = 0.0;
  for (final tx in transactions) {
    if (!spentInMonth(tx.spentOn, month)) continue;
    final category = byId[tx.categoryId];
    if (category == null) continue;
    final topId = category.parentId ?? category.id;
    if (topId == topCategoryId) total += tx.amount;
  }
  return total;
}

double totalActualSpendForMonth(
  List<SpendTransaction> transactions,
  DateTime month,
) {
  return transactions.fold<double>(
    0,
    (sum, tx) => sum + (spentInMonth(tx.spentOn, month) ? tx.amount : 0),
  );
}

/// First month that should contribute leftover to [month].
///
/// Uses the earliest logged spend when history exists; otherwise the previous
/// month so a newly budgeted category still carries unused funds forward
/// without inventing years of empty envelopes.
DateTime resolveBudgetLookbackStart({
  required DateTime month,
  List<SpendTransaction> transactions = const [],
  DateTime? explicitStart,
}) {
  if (explicitStart != null) return monthStart(explicitStart);
  DateTime? earliest;
  for (final tx in transactions) {
    final spentMonth = monthStart(tx.spentOn);
    if (earliest == null || spentMonth.isBefore(earliest)) {
      earliest = spentMonth;
    }
  }
  final previous = previousMonth(monthStart(month));
  if (earliest == null) return previous;
  return earliest.isBefore(previous) ? earliest : previous;
}

/// Effective budget = base monthly cap + unspent from previous months.
///
/// Rollover chains month-to-month from [lookbackStart] (inclusive).
/// Overspend does not create negative rollover. The target month's spend
/// starts from zero; only leftover budget is carried in.
///
/// When [rolloverUsesActuals] is true, unspent is computed from logged
/// [transactions]; otherwise from planned [expenses].
double effectiveCategoryBudget({
  required double baseBudget,
  required String topCategoryId,
  required List<Expense> expenses,
  required Map<String, BudgetCategory> byId,
  required DateTime month,
  DateTime? lookbackStart,
  List<SpendTransaction> transactions = const [],
  bool rolloverUsesActuals = true,
}) {
  final target = monthStart(month);
  final start = resolveBudgetLookbackStart(
    month: target,
    transactions: transactions,
    explicitStart: lookbackStart,
  );

  var cursor = start;
  var available = baseBudget;
  while (cursor.isBefore(target)) {
    final spend = rolloverUsesActuals
        ? categoryActualSpendForMonth(
            topCategoryId: topCategoryId,
            transactions: transactions,
            byId: byId,
            month: cursor,
          )
        : categorySpendForMonth(
            topCategoryId: topCategoryId,
            expenses: expenses,
            byId: byId,
            month: cursor,
          );
    final unspent = math.max(0.0, available - spend);
    cursor = DateTime(cursor.year, cursor.month + 1);
    available = baseBudget + unspent;
  }
  return available;
}

BudgetSummary buildBudgetSummary({
  required List<IncomeSource> incomes,
  required List<Expense> expenses,
  required List<BudgetCategory> categories,
  required DateTime month,
  DateTime? budgetLookbackStart,
  List<SavingGoal> savingGoals = const [],
  List<SpendTransaction> transactions = const [],
  bool rolloverUsesActuals = true,
}) {
  final monthKey = monthStart(month);
  final totalIncome = incomes.fold<double>(
    0,
    (sum, i) => sum + incomeForMonth(i, monthKey),
  );
  final totalExpenses = expenses.fold<double>(
    0,
    (sum, e) => sum + expenseForMonth(e, monthKey),
  );
  final totalActualExpenses = totalActualSpendForMonth(transactions, monthKey);
  final totalSavings = savingGoals.fold<double>(
    0,
    (sum, g) => sum + savingForMonth(g, monthKey),
  );

  final byId = {for (final c in categories) c.id: c};
  final Map<String, double> topLevelTotals = {};
  final Map<String, double> topLevelActuals = {};

  for (final expense in expenses) {
    final amount = expenseForMonth(expense, monthKey);
    if (amount == 0) continue;
    final category = byId[expense.categoryId];
    if (category == null) continue;
    final topId = category.parentId ?? category.id;
    topLevelTotals.update(topId, (v) => v + amount, ifAbsent: () => amount);
  }

  for (final tx in transactions) {
    if (!spentInMonth(tx.spentOn, monthKey)) continue;
    final category = byId[tx.categoryId];
    if (category == null) continue;
    final topId = category.parentId ?? category.id;
    topLevelActuals.update(
      topId,
      (v) => v + tx.amount,
      ifAbsent: () => tx.amount,
    );
    topLevelTotals.putIfAbsent(topId, () => 0);
  }

  // Include top-level categories that have a budget even with zero spend.
  for (final category in categories) {
    if (category.isTopLevel && category.hasBudget) {
      topLevelTotals.putIfAbsent(category.id, () => 0);
    }
  }

  final breakdown =
      topLevelTotals.entries.map((e) {
        final cat = byId[e.key];
        final base = cat?.monthlyBudget;
        final actual = topLevelActuals[e.key] ?? 0;
        double? budget;
        double rollover = 0;
        double? remaining;
        if (base != null) {
          budget = effectiveCategoryBudget(
            baseBudget: base,
            topCategoryId: e.key,
            expenses: expenses,
            byId: byId,
            month: monthKey,
            lookbackStart:
                budgetLookbackStart ??
                resolveBudgetLookbackStart(
                  month: monthKey,
                  transactions: transactions,
                ),
            transactions: transactions,
            rolloverUsesActuals: rolloverUsesActuals,
          );
          rollover = math.max(0.0, budget - base);
          // Envelope remaining vs the same basis used for rollover.
          remaining = budget - (rolloverUsesActuals ? actual : e.value);
        }
        return CategoryBreakdown(
          categoryId: e.key,
          name: cat?.name ?? 'Other',
          amount: e.value,
          actualAmount: actual,
          baseBudget: base,
          rollover: rollover,
          budget: budget,
          remaining: remaining,
        );
      }).toList()..sort((a, b) {
        // Budgeted categories first, then by planned spend.
        final aBudget = a.hasBudget ? 0 : 1;
        final bBudget = b.hasBudget ? 0 : 1;
        if (aBudget != bBudget) return aBudget.compareTo(bBudget);
        final byPlanned = b.amount.compareTo(a.amount);
        if (byPlanned != 0) return byPlanned;
        return b.actualAmount.compareTo(a.actualAmount);
      });

  return BudgetSummary(
    month: monthKey,
    totalIncome: totalIncome,
    totalExpenses: totalExpenses,
    totalActualExpenses: totalActualExpenses,
    totalSavings: totalSavings,
    remaining: totalIncome - totalExpenses - totalSavings,
    actualRemaining: totalIncome - totalActualExpenses - totalSavings,
    categoryBreakdown: breakdown,
  );
}
