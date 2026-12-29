class BudgetCategory {
  const BudgetCategory({
    required this.id,
    required this.userId,
    required this.name,
    required this.sortOrder,
    this.parentId,
    this.monthlyBudget,
    this.iconKey,
  });

  final String id;
  final String userId;
  final String name;
  final int sortOrder;
  final String? parentId;

  /// Recurring monthly cap. Null means no budget for this category.
  final double? monthlyBudget;

  /// Stable icon catalog key chosen by the user. Null falls back to name matching.
  final String? iconKey;

  bool get isTopLevel => parentId == null;

  bool get hasBudget => monthlyBudget != null;

  factory BudgetCategory.fromJson(Map<String, dynamic> json) {
    return BudgetCategory(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      parentId: json['parent_id'] as String?,
      monthlyBudget: (json['monthly_budget'] as num?)?.toDouble(),
      iconKey: json['icon_key'] as String?,
    );
  }

  Map<String, dynamic> toCacheJson() => {
    'id': id,
    'user_id': userId,
    'name': name,
    'sort_order': sortOrder,
    'parent_id': parentId,
    'monthly_budget': monthlyBudget,
    'icon_key': iconKey,
  };

  Map<String, dynamic> toInsertJson() => {
    'name': name,
    'sort_order': sortOrder,
    'parent_id': ?parentId,
    'monthly_budget': ?monthlyBudget,
    'icon_key': ?iconKey,
  };
}

class CategorySeed {
  const CategorySeed(this.name, [this.children = const [], this.iconKey]);

  final String name;
  final List<String> children;
  final String? iconKey;
}
