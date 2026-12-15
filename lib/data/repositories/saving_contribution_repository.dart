import '../../domain/models/saving_contribution.dart';
import '../neon/data_api_client.dart';

class SavingContributionRepository {
  SavingContributionRepository(this._api);

  final DataApiClient _api;

  Future<List<SavingContribution>> list() async {
    final rows = await _api.get(
      'saving_contributions',
      query: {
        'order': 'contributed_on.desc,created_at.desc',
      },
    );
    return rows.map(SavingContribution.fromJson).toList();
  }

  Future<SavingContribution> create({
    required String goalId,
    required double amount,
    required DateTime contributedOn,
    String? notes,
  }) async {
    final body = {
      'goal_id': goalId,
      'amount': amount,
      'contributed_on':
          '${contributedOn.year.toString().padLeft(4, '0')}-'
          '${contributedOn.month.toString().padLeft(2, '0')}-'
          '${contributedOn.day.toString().padLeft(2, '0')}',
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };
    final rows = await _api.insert('saving_contributions', body);
    return SavingContribution.fromJson(rows.first);
  }

  Future<SavingContribution> update(SavingContribution contribution) async {
    final rows = await _api.update(
      'saving_contributions',
      query: {
        'id': 'eq.${contribution.id}',
      },
      body: contribution.toUpdateJson(),
    );
    return SavingContribution.fromJson(rows.first);
  }

  Future<void> delete(String id) async {
    await _api.delete(
      'saving_contributions',
      query: {
        'id': 'eq.$id',
      },
    );
  }

  /// Re-insert/update with the same id (for undo delete).
  Future<SavingContribution> restore(SavingContribution contribution) async {
    final body = contribution.toCacheJson()..remove('user_id');
    final rows = await _api.upsert('saving_contributions', body);
    return SavingContribution.fromJson(rows.first);
  }
}
