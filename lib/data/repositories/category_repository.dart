import '../../domain/default_categories.dart';
import '../../domain/models/category.dart';
import '../neon/data_api_client.dart';

class CategoryRepository {
  CategoryRepository(this._api);

  final DataApiClient _api;

  Future<List<BudgetCategory>> list() async {
    final rows = await _api.get(
      'categories',
      query: {'order': 'sort_order.asc,name.asc'},
    );
    return rows.map(BudgetCategory.fromJson).toList();
  }

  Future<BudgetCategory> create({
    required String name,
    String? parentId,
    int sortOrder = 0,
    String? iconKey,
  }) async {
    final body = {
      'name': name,
      'sort_order': sortOrder,
      'parent_id': ?parentId,
      'icon_key': ?iconKey,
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
    await _api.delete('categories', query: {'id': 'eq.$id'});
  }

  /// Re-insert/update a category with the same id (for undo delete).
  Future<BudgetCategory> restore(BudgetCategory category) async {
    final rows = await _api.upsert('categories', {
      'id': category.id,
      'name': category.name,
      'sort_order': category.sortOrder,
      'parent_id': category.parentId,
      'monthly_budget': category.monthlyBudget,
      'icon_key': category.iconKey,
    });
    return BudgetCategory.fromJson(rows.first);
  }

  /// Seeds main categories for empty accounts, then removes leftover default
  /// subcategories from older seeds. Returns true if any rows were deleted.
  Future<bool> seedDefaultsIfNeeded() async {
    final existing = await list();
    if (existing.isEmpty) {
      var sort = 0;
      for (final seed in defaultCategorySeeds) {
        await create(name: seed.name, sortOrder: sort++, iconKey: seed.iconKey);
      }
    }
    return removeLegacySeededSubcategories();
  }

  /// Moves expenses/spend off former default children, then deletes those children.
  Future<bool> removeLegacySeededSubcategories() async {
    final categories = await list();
    final byId = {for (final c in categories) c.id: c};
    var changed = false;

    for (final child in categories.where((c) => c.parentId != null)) {
      final parent = byId[child.parentId];
      if (parent == null) continue;
      if (!isLegacySeededSubcategory(
        parentName: parent.name,
        childName: child.name,
      )) {
        continue;
      }

      await _reassignCategory(fromId: child.id, toId: parent.id);
      await delete(child.id);
      changed = true;
    }
    return changed;
  }

  Future<void> _reassignCategory({
    required String fromId,
    required String toId,
  }) async {
    await _api.update(
      'expenses',
      query: {'category_id': 'eq.$fromId'},
      body: {'category_id': toId},
    );
    try {
      await _api.update(
        'spend_transactions',
        query: {'category_id': 'eq.$fromId'},
        body: {'category_id': toId},
      );
    } catch (_) {
      // Spend table may be missing on older branches.
    }
  }
}
