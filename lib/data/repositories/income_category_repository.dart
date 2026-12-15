import '../../domain/models/income_category.dart';
import '../neon/data_api_client.dart';

class IncomeCategoryRepository {
  IncomeCategoryRepository(this._api);

  final DataApiClient _api;

  Future<List<IncomeCategory>> list() async {
    final rows = await _api.get(
      'income_categories',
      query: {
        'order': 'sort_order.asc,name.asc',
      },
    );
    return rows.map(IncomeCategory.fromJson).toList();
  }

  Future<IncomeCategory> create({
    required String name,
    int sortOrder = 0,
  }) async {
    final rows = await _api.insert('income_categories', {
      'name': name,
      'sort_order': sortOrder,
    });
    return IncomeCategory.fromJson(rows.first);
  }

  Future<void> delete(String id) async {
    await _api.delete(
      'income_categories',
      query: {'id': 'eq.$id'},
    );
  }

  /// Re-insert/update with the same id (for undo delete).
  Future<IncomeCategory> restore(IncomeCategory category) async {
    final rows = await _api.upsert(
      'income_categories',
      {
        'id': category.id,
        'name': category.name,
        'sort_order': category.sortOrder,
      },
    );
    return IncomeCategory.fromJson(rows.first);
  }

  Future<void> seedDefaultsIfNeeded() async {
    final existing = await list();
    if (existing.isNotEmpty) return;

    var sort = 0;
    for (final seed in defaultIncomeCategorySeeds) {
      await create(name: seed.name, sortOrder: sort++);
    }
  }
}
