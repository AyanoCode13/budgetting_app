import '../../domain/models/bank_account.dart';
import '../../domain/models/bank_connection.dart';
import '../../domain/models/bank_transaction.dart';
import '../neon/data_api_client.dart';

class BankRepository {
  BankRepository(this._api);

  final DataApiClient _api;

  Future<List<BankConnection>> listConnections() async {
    final rows = await _api.get(
      'bank_connections',
      query: {'order': 'created_at.desc'},
    );
    return rows.map(BankConnection.fromJson).toList();
  }

  Future<List<LinkedBankAccount>> listAccounts() async {
    final rows = await _api.get(
      'bank_accounts',
      query: {'order': 'name.asc'},
    );
    return rows.map(LinkedBankAccount.fromJson).toList();
  }

  Future<List<BankInboxTransaction>> listPendingInbox() async {
    final rows = await _api.get(
      'bank_transactions',
      query: {
        'review_status': 'eq.pending',
        'order': 'booked_on.desc,created_at.desc',
      },
    );
    return rows.map(BankInboxTransaction.fromJson).toList();
  }

  /// Ignore keeps the provider row for idempotent resync and skips spend.
  Future<void> ignoreTransaction(String id) async {
    await _api.update(
      'bank_transactions',
      query: {'id': 'eq.$id'},
      body: {'review_status': 'ignored'},
    );
  }

  Future<void> updateSuggestedCategory({
    required String id,
    required String categoryId,
  }) async {
    await _api.update(
      'bank_transactions',
      query: {'id': 'eq.$id'},
      body: {'category_id': categoryId},
    );
  }
}
