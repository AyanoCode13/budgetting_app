import '../../domain/models/bank_models.dart';
import '../neon/data_api_client.dart';
import '../premium/premium_api_client.dart';

class PremiumRepository {
  PremiumRepository({
    required PremiumApiClient api,
    required DataApiClient dataApi,
  })  : _api = api,
        _dataApi = dataApi;

  final PremiumApiClient _api;
  final DataApiClient _dataApi;

  Future<PremiumStatus> status() async {
    try {
      final json = await _api.get('/billing/status');
      return PremiumStatus.fromJson(json);
    } catch (_) {
      final rows = await _dataApi.get(
        'profiles',
        query: {'select': 'premium_status,premium_until'},
      );
      if (rows.isEmpty) return PremiumStatus.free();
      return PremiumStatus.fromJson(rows.first);
    }
  }

  Future<String> checkoutUrl() async {
    final json = await _api.post('/billing/checkout');
    final url = json['url'] as String?;
    if (url == null || url.isEmpty) {
      throw PremiumApiException('Checkout URL missing');
    }
    return url;
  }

  Future<String> portalUrl() async {
    final json = await _api.post('/billing/portal');
    final url = json['url'] as String?;
    if (url == null || url.isEmpty) {
      throw PremiumApiException('Portal URL missing');
    }
    return url;
  }

  Future<List<BankInstitution>> institutions({String country = 'RO'}) async {
    final json = await _api.get(
      '/banks/institutions',
      query: {'country': country},
    );
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .map((e) => BankInstitution.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<({String connectionId, String url})> connect({
    required String institutionId,
    required String institutionName,
  }) async {
    final json = await _api.post(
      '/banks/connect',
      body: {
        'institutionId': institutionId,
        'institutionName': institutionName,
      },
    );
    return (
      connectionId: json['connectionId'] as String,
      url: json['url'] as String,
    );
  }

  Future<void> finishLink(String connectionId) async {
    await _api.post('/banks/callback', body: {'connectionId': connectionId});
  }

  Future<int> sync() async {
    final json = await _api.post('/banks/sync');
    return (json['imported'] as num?)?.toInt() ?? 0;
  }

  Future<void> confirm(String id, {String? categoryId}) async {
    await _api.post(
      '/banks/transactions/$id/confirm',
      body: {'categoryId': ?categoryId},
    );
  }

  Future<void> ignore(String id) async {
    await _api.post('/banks/transactions/$id/ignore');
  }

  Future<List<BankConnection>> connections() async {
    final rows = await _dataApi.get(
      'bank_connections',
      query: {'order': 'created_at.desc'},
    );
    return rows.map(BankConnection.fromJson).toList();
  }

  Future<List<BankAccount>> accounts() async {
    final rows = await _dataApi.get('bank_accounts');
    return rows.map(BankAccount.fromJson).toList();
  }

  Future<List<BankInboxTransaction>> pendingInbox() async {
    final rows = await _dataApi.get(
      'bank_transactions',
      query: {
        'review_status': 'eq.pending',
        'order': 'booked_on.desc',
      },
    );
    return rows.map(BankInboxTransaction.fromJson).toList();
  }
}
