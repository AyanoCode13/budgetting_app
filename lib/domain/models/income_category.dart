class IncomeCategory {
  const IncomeCategory({
    required this.id,
    required this.userId,
    required this.name,
    required this.sortOrder,
  });

  final String id;
  final String userId;
  final String name;
  final int sortOrder;

  factory IncomeCategory.fromJson(Map<String, dynamic> json) {
    return IncomeCategory(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toCacheJson() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'sort_order': sortOrder,
      };
}

class IncomeCategorySeed {
  const IncomeCategorySeed(this.name);

  final String name;
}

const defaultIncomeCategorySeeds = <IncomeCategorySeed>[
  IncomeCategorySeed('Salary'),
  IncomeCategorySeed('Dividends'),
  IncomeCategorySeed('Freelance'),
  IncomeCategorySeed('Interest'),
  IncomeCategorySeed('Rental'),
  IncomeCategorySeed('Other'),
];
