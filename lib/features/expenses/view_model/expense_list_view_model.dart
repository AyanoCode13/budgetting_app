import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/notifications/reminder_scheduler.dart';
import '../../../di/providers.dart';
import '../../../domain/budget_math.dart';
import '../../../domain/models/cadence.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/expense.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/cadence_l10n.dart';
import '../../home/view_model/home_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';

class ExpenseListItemUi {
  const ExpenseListItemUi({
    required this.expense,
    required this.subtitle,
  });

  final Expense expense;
  final String subtitle;
}

class ExpenseGroupUi {
  const ExpenseGroupUi({
    required this.title,
    required this.items,
  });

  final String title;
  final List<ExpenseListItemUi> items;
}

class ExpenseListUiState {
  const ExpenseListUiState({
    required this.groups,
    required this.categories,
    this.errorMessage,
  });

  final AsyncValue<List<ExpenseGroupUi>> groups;
  final List<BudgetCategory> categories;
  final String? errorMessage;

  bool get hasCategories => categories.isNotEmpty;
}

final expenseListViewModelProvider =
    StateNotifierProvider<ExpenseListViewModel, ExpenseListUiState>((ref) {
  return ExpenseListViewModel(ref);
});

class ExpenseListViewModel extends StateNotifier<ExpenseListUiState> {
  ExpenseListViewModel(this._ref)
      : super(
          const ExpenseListUiState(
            groups: AsyncValue.loading(),
            categories: [],
          ),
        ) {
    _ref.listen(expensesModelProvider, (previous, next) => _rebuild());
    _ref.listen(categoriesModelProvider, (previous, next) => _rebuild());
    _ref.listen(settingsViewModelProvider, (previous, next) => _rebuild());
    _ref.listen(appLocalizationsProvider, (previous, next) => _rebuild());
    _rebuild();
  }

  final Ref _ref;

  Future<void> refresh() async {
    _ref.invalidate(expensesModelProvider);
    _ref.invalidate(categoriesModelProvider);
  }

  Future<void> delete(String id) async {
    try {
      await _ref.read(expenseRepositoryProvider).delete(id);
      _ref.invalidate(expensesModelProvider);
      await _ref.read(reminderSchedulerProvider).rescheduleAll();
    } catch (e) {
      state = ExpenseListUiState(
        groups: state.groups,
        categories: state.categories,
        errorMessage: e.toString(),
      );
    }
  }

  void clearError() {
    state = ExpenseListUiState(
      groups: state.groups,
      categories: state.categories,
    );
  }

  void _rebuild() {
    final expensesAsync = _ref.read(expensesModelProvider);
    final categoriesAsync = _ref.read(categoriesModelProvider);
    final categories = categoriesAsync.valueOrNull ?? const <BudgetCategory>[];
    final settings = _ref.read(settingsViewModelProvider);
    final l10n = _ref.read(appLocalizationsProvider);

    if (expensesAsync.isLoading || categoriesAsync.isLoading) {
      state = ExpenseListUiState(
        groups: const AsyncValue.loading(),
        categories: categories,
      );
      return;
    }
    if (expensesAsync.hasError) {
      state = ExpenseListUiState(
        groups: AsyncValue.error(expensesAsync.error!, StackTrace.current),
        categories: categories,
      );
      return;
    }
    if (categoriesAsync.hasError) {
      state = ExpenseListUiState(
        groups: AsyncValue.error(categoriesAsync.error!, StackTrace.current),
        categories: categories,
      );
      return;
    }

    state = ExpenseListUiState(
      groups: AsyncValue.data(
        _group(
          expensesAsync.requireValue,
          categories,
          settings: settings,
          l10n: l10n,
        ),
      ),
      categories: categories,
    );
  }

  static List<ExpenseGroupUi> _group(
    List<Expense> expenses,
    List<BudgetCategory> categories, {
    required SettingsUiState settings,
    required AppLocalizations l10n,
  }) {
    final byId = {for (final c in categories) c.id: c};
    final grouped = <String, List<Expense>>{};
    for (final expense in expenses) {
      final cat = byId[expense.categoryId];
      final topId = cat?.parentId ?? cat?.id ?? 'unknown';
      grouped.putIfAbsent(topId, () => []).add(expense);
    }

    final keys = grouped.keys.toList()
      ..sort((a, b) {
        final an = byId[a]?.name ?? 'Other';
        final bn = byId[b]?.name ?? 'Other';
        return an.compareTo(bn);
      });

    return keys.map((topId) {
      final items = grouped[topId]!.map((item) {
        final cat = byId[item.categoryId];
        final subLabel = cat?.parentId == null ? null : cat?.name;
        final monthly = monthlyEquivalent(item.amount, item.cadence);
        final subtitle = [
          ?subLabel,
          item.cadence.localize(l10n),
          settings.money(item.amount),
          if (item.cadence != Cadence.monthly)
            '${settings.money(monthly)}${l10n.perMonth}',
        ].join(' · ');
        return ExpenseListItemUi(expense: item, subtitle: subtitle);
      }).toList();

      return ExpenseGroupUi(
        title: byId[topId]?.name ?? 'Other',
        items: items,
      );
    }).toList();
  }
}
