class CategoryBreakdown {
  const CategoryBreakdown({
    required this.categoryId,
    required this.name,
    required this.amount,
  });

  final String categoryId;
  final String name;
  final double amount;
}

class BudgetSummary {
  const BudgetSummary({
    required this.month,
    required this.totalIncome,
    required this.totalExpenses,
    required this.remaining,
    required this.categoryBreakdown,
  });

  final DateTime month;
  final double totalIncome;
  final double totalExpenses;
  final double remaining;
  final List<CategoryBreakdown> categoryBreakdown;
}
