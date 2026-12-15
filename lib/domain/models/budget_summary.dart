class CategoryBreakdown {
  const CategoryBreakdown({
    required this.categoryId,
    required this.name,
    required this.amount,
    this.actualAmount = 0,
    this.baseBudget,
    this.rollover = 0,
    this.budget,
    this.remaining,
  });

  final String categoryId;
  final String name;

  /// Planned spend for the month (rolled up from subcategories).
  final double amount;

  /// Logged actual spend for the month (rolled up from subcategories).
  final double actualAmount;

  /// Recurring monthly cap (before rollover). Null = no budget set.
  final double? baseBudget;

  /// Unspent amount carried from the previous month.
  final double rollover;

  /// Effective budget for the month: base + rollover. Null = no budget.
  final double? budget;

  /// budget − spend used for envelopes (actual or planned). Null = no budget.
  final double? remaining;

  /// actualAmount - planned amount (positive = over plan).
  double get variance => actualAmount - amount;

  bool get hasBudget => budget != null;
}

class BudgetSummary {
  const BudgetSummary({
    required this.month,
    required this.totalIncome,
    required this.totalExpenses,
    required this.totalActualExpenses,
    required this.totalSavings,
    required this.remaining,
    required this.actualRemaining,
    required this.categoryBreakdown,
  });

  final DateTime month;
  final double totalIncome;

  /// Planned expenses for the month (from templates).
  final double totalExpenses;

  /// Logged actual spend for the month.
  final double totalActualExpenses;

  /// Monthly-equivalent of active saving contributions.
  final double totalSavings;

  /// income − planned expenses − savings.
  final double remaining;

  /// income − actual expenses − savings.
  final double actualRemaining;

  /// actual − planned (positive = over plan).
  double get spendVariance => totalActualExpenses - totalExpenses;

  final List<CategoryBreakdown> categoryBreakdown;
}
