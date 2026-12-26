import '../../domain/models/premium_entitlement.dart';
import '../neon/data_api_client.dart';

class PremiumRepository {
  PremiumRepository(this._api);

  final DataApiClient _api;

  /// Reads entitlement from `profiles`. Missing premium columns (pre-migration)
  /// are treated as a free account so the rest of the app keeps working.
  Future<PremiumEntitlement> loadEntitlement(String userId) async {
    try {
      final row = await _api.getSingle(
        'profiles',
        query: {
          'id': 'eq.$userId',
          'select': 'id,premium_status,premium_until',
        },
      );
      return PremiumEntitlement.fromJson(row);
    } on DataApiException catch (e) {
      if (_missingPremiumSchema(e.message)) {
        return PremiumEntitlement.free;
      }
      rethrow;
    }
  }

  static bool _missingPremiumSchema(String message) {
    final lower = message.toLowerCase();
    return lower.contains('premium_status') ||
        lower.contains('premium_until') ||
        lower.contains('pgrst') ||
        lower.contains('column') ||
        lower.contains('404');
  }
}
