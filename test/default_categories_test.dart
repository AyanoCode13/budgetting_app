import 'package:budget_planner/domain/default_categories.dart';
import 'package:budget_planner/domain/models/category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('new accounts seed only main categories', () {
    expect(defaultCategorySeeds.map((seed) => seed.name), [
      'Utilities',
      'Bills',
      'Groceries',
      'Subscriptions',
      'Gym',
      'Investments',
      'Savings',
      'Transport',
      'Housing',
    ]);
    expect(defaultCategorySeeds.every((seed) => seed.children.isEmpty), isTrue);
    expect(
      defaultCategorySeeds.firstWhere((seed) => seed.name == 'Bills').iconKey,
      'bills',
    );
  });

  test('legacy seeded children are recognized by parent and child name', () {
    expect(
      isLegacySeededSubcategory(parentName: 'Utilities', childName: 'Gas'),
      isTrue,
    );
    expect(
      isLegacySeededSubcategory(
        parentName: 'Subscriptions',
        childName: 'Streaming',
      ),
      isTrue,
    );
    expect(
      isLegacySeededSubcategory(
        parentName: 'Subscriptions',
        childName: 'YouTube',
      ),
      isFalse,
    );
  });

  test('category cache JSON keeps a chosen icon key', () {
    const category = BudgetCategory(
      id: 'c1',
      userId: 'u1',
      name: 'Streaming',
      sortOrder: 1,
      parentId: 'p1',
      iconKey: 'tv',
    );
    final restored = BudgetCategory.fromJson(category.toCacheJson());
    expect(restored.iconKey, 'tv');
    expect(restored.parentId, 'p1');
  });
}
