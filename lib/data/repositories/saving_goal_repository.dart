import '../../domain/models/saving_goal.dart';
import '../neon/data_api_client.dart';

class SavingGoalRepository {
  SavingGoalRepository(this._api);

  final DataApiClient _api;

  Future<List<SavingGoal>> list() async {
    final rows = await _api.get(
      'saving_goals',
      query: {
        'order': 'created_at.asc',
      },
    );
    return rows.map(SavingGoal.fromJson).toList();
  }

  Future<SavingGoal> create({
    required String name,
    double? targetAmount,
    required double periodicAmount,
    required String cadence,
    DateTime? targetDate,
  }) async {
    final body = {
      'name': name,
      'target_amount': ?targetAmount,
      'periodic_amount': periodicAmount,
      'cadence': cadence,
      if (targetDate != null)
        'target_date':
            '${targetDate.year.toString().padLeft(4, '0')}-'
            '${targetDate.month.toString().padLeft(2, '0')}-'
            '${targetDate.day.toString().padLeft(2, '0')}',
    };
    final rows = await _api.insert('saving_goals', body);
    return SavingGoal.fromJson(rows.first);
  }

  Future<SavingGoal> update(SavingGoal goal) async {
    final rows = await _api.update(
      'saving_goals',
      query: {
        'id': 'eq.${goal.id}',
      },
      body: goal.toUpdateJson(),
    );
    return SavingGoal.fromJson(rows.first);
  }

  Future<void> delete(String id) async {
    await _api.delete(
      'saving_goals',
      query: {
        'id': 'eq.$id',
      },
    );
  }

  /// Re-insert/update with the same id (for undo delete).
  Future<SavingGoal> restore(SavingGoal goal) async {
    final body = goal.toCacheJson()..remove('user_id');
    final rows = await _api.upsert('saving_goals', body);
    return SavingGoal.fromJson(rows.first);
  }
}