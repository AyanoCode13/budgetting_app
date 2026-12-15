import '../../domain/default_categories.dart';
import '../../domain/models/category.dart';
import '../neon/data_api_client.dart';

class CategoryRepository {
  CategoryRepository(this._api);

  final DataApiClient _api;

  Future<List<BudgetCategory>> list() async {
    final rows = await _api.get(
      'categories',
      query: {
        'order': 'sort_order.asc,name.asc',
      },
    );
    return rows.map(BudgetCategory.fromJson).toList();
  }

  Future<BudgetCategory> create({
    required String name,
    String? parentId,
    int sortOrder = 0,
  }) async {
    final body = {
      'name': name,
      'sort_order': sortOrder,
      'parent_id': ?parentId,
    };
    final rows = await _api.insert('categories', body);
    return BudgetCategory.fromJson(rows.first);
  }

  Future<BudgetCategory> setMonthlyBudget({
    required String id,
    required double? monthlyBudget,
  }) async {
    final rows = await _api.update(
      'categories',
      query: {'id': 'eq.$id'},
      body: {'monthly_budget': monthlyBudget},
    );
    return BudgetCategory.fromJson(rows.first);
  }

  Future<void> delete(String id) async {
    await _api.delete(
      'categories',
      query: {
        'id': 'eq.$id',
      },
    );
  }

  /// Re-insert/update a category with the same id (for undo delete).
  Future<BudgetCategory> restore(BudgetCategory category) async {
    final rows = await _api.upsert(
      'categories',
      {
        'id': category.id,
        'name': category.name,
        'sort_order': category.sortOrder,
        'parent_id': category.parentId,
        'monthly_budget': category.monthlyBudget,
      },
    );
    return BudgetCategory.fromJson(rows.first);
  }

  Future<void> seedDefaultsIfNeeded() async {
    final existing = await list();
    if (existing.isNotEmpty) return;

    var sort = 0;
    for (final seed in defaultCategorySeeds) {
      final parent = await create(name: seed.name, sortOrder: sort++);
      var childSort = 0;
      for (final child in seed.children) {
        await create(
          name: child,
          parentId: parent.id,
          sortOrder: childSort++,
        );
      }
    }
  }
}
