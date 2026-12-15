import '../../domain/models/spend_transaction.dart';
import '../neon/data_api_client.dart';

class SpendTransactionRepository {
  SpendTransactionRepository(this._api);

  final DataApiClient _api;

  Future<List<SpendTransaction>> list() async {
    final rows = await _api.get(
      'spend_transactions',
      query: {
        'order': 'spent_on.desc,created_at.desc',
      },
    );
    return rows.map(SpendTransaction.fromJson).toList();
  }

  Future<SpendTransaction> create({
    required String categoryId,
    required double amount,
    required DateTime spentOn,
    String? expenseId,
    String? notes,
  }) async {
    final body = {
      'category_id': categoryId,
      'amount': amount,
      'spent_on':
          '${spentOn.year.toString().padLeft(4, '0')}-'
          '${spentOn.month.toString().padLeft(2, '0')}-'
          '${spentOn.day.toString().padLeft(2, '0')}',
      'expense_id': ?expenseId,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };
    final rows = await _api.insert('spend_transactions', body);
    return SpendTransaction.fromJson(rows.first);
  }

  Future<SpendTransaction> update(SpendTransaction transaction) async {
    final rows = await _api.update(
      'spend_transactions',
      query: {
        'id': 'eq.${transaction.id}',
      },
      body: transaction.toUpdateJson(),
    );
    return SpendTransaction.fromJson(rows.first);
  }

  Future<void> delete(String id) async {
    await _api.delete(
      'spend_transactions',
      query: {
        'id': 'eq.$id',
      },
    );
  }
}
