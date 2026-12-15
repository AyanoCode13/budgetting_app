import '../../domain/models/income_source.dart';
import '../neon/data_api_client.dart';

class IncomeRepository {
  IncomeRepository(this._api);

  final DataApiClient _api;

  Future<List<IncomeSource>> list() async {
    final rows = await _api.get(
      'income_sources',
      query: {
        'order': 'created_at.asc',
      },
    );
    return rows.map(IncomeSource.fromJson).toList();
  }

  Future<IncomeSource> create({
    required String name,
    required double amount,
    required String cadence,
    required String categoryId,
    DateTime? startsOn,
  }) async {
    final body = {
      'name': name,
      'amount': amount,
      'cadence': cadence,
      'category_id': categoryId,
      if (startsOn != null)
        'starts_on':
            '${startsOn.year.toString().padLeft(4, '0')}-'
            '${startsOn.month.toString().padLeft(2, '0')}-'
            '${startsOn.day.toString().padLeft(2, '0')}',
    };
    final rows = await _api.insert('income_sources', body);
    return IncomeSource.fromJson(rows.first);
  }

  Future<IncomeSource> update(IncomeSource source) async {
    final rows = await _api.update(
      'income_sources',
      query: {
        'id': 'eq.${source.id}',
      },
      body: source.toUpdateJson(),
    );
    return IncomeSource.fromJson(rows.first);
  }

  Future<void> delete(String id) async {
    await _api.delete(
      'income_sources',
      query: {
        'id': 'eq.$id',
      },
    );
  }

  /// Re-insert/update with the same id (for undo delete).
  Future<IncomeSource> restore(IncomeSource source) async {
    final body = source.toCacheJson()..remove('user_id');
    final rows = await _api.upsert('income_sources', body);
    return IncomeSource.fromJson(rows.first);
  }
}
