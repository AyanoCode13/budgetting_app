import '../../domain/backup/backup_bundle.dart';
import '../../domain/models/category.dart';
import '../../domain/models/expense.dart';
import '../../domain/models/income_category.dart';
import '../../domain/models/income_source.dart';
import '../../domain/models/saving_contribution.dart';
import '../../domain/models/saving_goal.dart';
import '../../domain/models/spend_transaction.dart';
import '../neon/data_api_client.dart';

/// Upserts backup rows in FK-safe order. Omits `user_id` (server default + RLS).
class BackupRepository {
  BackupRepository(this._api);

  final DataApiClient _api;

  Future<void> restore(BackupBundle bundle) async {
    for (final row in bundle.incomeCategories) {
      await _api.upsert('income_categories', _incomeCategoryBody(row));
    }

    for (final row in categoriesParentsFirst(bundle.categories)) {
      await _api.upsert('categories', _categoryBody(row));
    }

    for (final row in bundle.incomes) {
      await _api.upsert('income_sources', _incomeBody(row));
    }

    for (final row in bundle.expenses) {
      await _api.upsert('expenses', _expenseBody(row));
    }

    for (final row in bundle.spendTransactions) {
      await _api.upsert('spend_transactions', _spendBody(row));
    }

    for (final row in bundle.savingGoals) {
      await _api.upsert('saving_goals', _savingGoalBody(row));
    }

    for (final row in bundle.savingContributions) {
      await _api.upsert('saving_contributions', _savingContributionBody(row));
    }
  }

  Map<String, dynamic> _incomeCategoryBody(IncomeCategory row) => {
        'id': row.id,
        'name': row.name,
        'sort_order': row.sortOrder,
      };

  Map<String, dynamic> _categoryBody(BudgetCategory row) => {
        'id': row.id,
        'name': row.name,
        'sort_order': row.sortOrder,
        'parent_id': row.parentId,
        'monthly_budget': row.monthlyBudget,
      };

  Map<String, dynamic> _incomeBody(IncomeSource row) {
    final cache = row.toCacheJson()..remove('user_id');
    return cache;
  }

  Map<String, dynamic> _expenseBody(Expense row) {
    final cache = row.toCacheJson()..remove('user_id');
    return cache;
  }

  Map<String, dynamic> _spendBody(SpendTransaction row) {
    final cache = row.toCacheJson()..remove('user_id');
    return cache;
  }

  Map<String, dynamic> _savingGoalBody(SavingGoal row) {
    final cache = row.toCacheJson()..remove('user_id');
    return cache;
  }

  Map<String, dynamic> _savingContributionBody(SavingContribution row) {
    final cache = row.toCacheJson()..remove('user_id');
    return cache;
  }
}
