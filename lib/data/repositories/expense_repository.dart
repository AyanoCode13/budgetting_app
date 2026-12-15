import '../../domain/models/expense.dart';
import '../neon/data_api_client.dart';

class ExpenseRepository {
  ExpenseRepository(this._api);

  final DataApiClient _api;

  Future<List<Expense>> list() async {
    final rows = await _api.get(
      'expenses',
      query: {
        'order': 'created_at.asc',
      },
    );
    return rows.map(Expense.fromJson).toList();
  }

  Future<Expense> create({
    required String categoryId,
    required String name,
    required double amount,
    required String cadence,
    DateTime? occursOn,
    String? notes,
    bool timeSensitive = false,
    int? notifyDaysBefore,
    int? dueDay,
  }) async {
    final body = {
      'category_id': categoryId,
      'name': name,
      'amount': amount,
      'cadence': cadence,
      if (occursOn != null)
        'occurs_on':
            '${occursOn.year.toString().padLeft(4, '0')}-'
            '${occursOn.month.toString().padLeft(2, '0')}-'
            '${occursOn.day.toString().padLeft(2, '0')}',
      if (notes != null && notes.isNotEmpty) 'notes': notes,
      'time_sensitive': timeSensitive,
      'notify_days_before': ?notifyDaysBefore,
      'due_day': ?dueDay,
    };
    final rows = await _api.insert('expenses', body);
    return Expense.fromJson(rows.first);
  }

  Future<Expense> update(Expense expense) async {
    final rows = await _api.update(
      'expenses',
      query: {
        'id': 'eq.${expense.id}',
      },
      body: expense.toUpdateJson(),
    );
    return Expense.fromJson(rows.first);
  }

  Future<void> delete(String id) async {
    await _api.delete(
      'expenses',
      query: {
        'id': 'eq.$id',
      },
    );
  }

  /// Re-insert/update with the same id (for undo delete).
  Future<Expense> restore(Expense expense) async {
    final body = expense.toCacheJson()..remove('user_id');
    final rows = await _api.upsert('expenses', body);
    return Expense.fromJson(rows.first);
  }
}
