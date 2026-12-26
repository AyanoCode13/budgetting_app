import '../../domain/models/bank_account.dart';
import '../../domain/models/bank_connection.dart';
import '../../domain/models/bank_transaction.dart';
import '../neon/data_api_client.dart';

/// Columns granted to `authenticated` in `011_premium_bank_sync.sql`.
/// Token ciphertext is omitted, so these lists must be explicit (`SELECT *` 403s).
const bankConnectionSelectColumns =
    'id,user_id,provider,provider_requisition_id,institution_id,'
    'institution_name,country,status,consent_expires_at,token_expires_at,'
    'created_at,updated_at';

const bankAccountSelectColumns =
    'id,user_id,connection_id,provider_account_id,name,iban_last4,currency,'
    'status,created_at,updated_at';

const bankTransactionSelectColumns =
    'id,user_id,account_id,provider_transaction_id,amount,currency,booked_on,'
    'merchant,description,category_id,confidence,review_status,'
    'spend_transaction_id,created_at,updated_at';

class BankRepository {
  BankRepository(this._api);

  final DataApiClient _api;

  Future<List<BankConnection>> listConnections() async {
    final rows = await _api.get(
      'bank_connections',
      query: {
        'select': bankConnectionSelectColumns,
        'order': 'created_at.desc',
      },
    );
    return rows.map(BankConnection.fromJson).toList();
  }

  Future<List<LinkedBankAccount>> listAccounts() async {
    final rows = await _api.get(
      'bank_accounts',
      query: {'select': bankAccountSelectColumns, 'order': 'name.asc'},
    );
    return rows.map(LinkedBankAccount.fromJson).toList();
  }

  Future<List<BankInboxTransaction>> listPendingInbox() async {
    final rows = await _api.get(
      'bank_transactions',
      query: {
        'select': bankTransactionSelectColumns,
        'review_status': 'eq.pending',
        'order': 'booked_on.desc,created_at.desc',
      },
    );
    return rows.map(BankInboxTransaction.fromJson).toList();
  }
}
