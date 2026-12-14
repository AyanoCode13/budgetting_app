class BudgetCategory {
  const BudgetCategory({
    required this.id,
    required this.userId,
    required this.name,
    required this.sortOrder,
    this.parentId,
  });

  final String id;
  final String userId;
  final String name;
  final int sortOrder;
  final String? parentId;

  bool get isTopLevel => parentId == null;

  factory BudgetCategory.fromJson(Map<String, dynamic> json) {
    return BudgetCategory(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      parentId: json['parent_id'] as String?,
    );
  }

  Map<String, dynamic> toInsertJson() => {
        'name': name,
        'sort_order': sortOrder,
        if (parentId != null) 'parent_id': parentId,
      };
}

class CategorySeed {
  const CategorySeed(this.name, [this.children = const []]);

  final String name;
  final List<String> children;
}
