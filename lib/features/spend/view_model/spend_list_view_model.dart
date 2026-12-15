import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../di/providers.dart';
import '../../../domain/budget_math.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/spend_transaction.dart';
import '../../home/view_model/home_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';

final spendTransactionsModelProvider =
    FutureProvider<List<SpendTransaction>>((ref) {
  return ref.watch(spendTransactionRepositoryProvider).list();
});

class SpendListItemUi {
  const SpendListItemUi({
    required this.transaction,
    required this.title,
    required this.subtitle,
  });

  final SpendTransaction transaction;
  final String title;
  final String subtitle;
}

class SpendListUiState {
  const SpendListUiState({
    required this.month,
    required this.monthLabel,
    required this.items,
    this.errorMessage,
  });

  final DateTime month;
  final String monthLabel;
  final AsyncValue<List<SpendListItemUi>> items;
  final String? errorMessage;
}

final spendListViewModelProvider =
    StateNotifierProvider<SpendListViewModel, SpendListUiState>((ref) {
  return SpendListViewModel(ref);
});

class SpendListViewModel extends StateNotifier<SpendListUiState> {
  SpendListViewModel(this._ref)
      : super(
          SpendListUiState(
            month: _currentMonth(),
            monthLabel: DateFormat.yMMMM().format(_currentMonth()),
            items: const AsyncValue.loading(),
          ),
        ) {
    _ref.listen(spendTransactionsModelProvider, (previous, next) => _rebuild());
    _ref.listen(categoriesModelProvider, (previous, next) => _rebuild());
    _ref.listen(expensesModelProvider, (previous, next) => _rebuild());
    _ref.listen(settingsViewModelProvider, (previous, next) => _rebuild());
    _ref.listen(appLocalizationsProvider, (previous, next) => _rebuild());
    _rebuild();
  }

  final Ref _ref;

  static DateTime _currentMonth() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  String _monthLabel(DateTime month) {
    final locale = _ref.read(settingsViewModelProvider).localeName;
    return DateFormat.yMMMM(locale).format(month);
  }

  void previousMonth() => _setMonth(
        DateTime(state.month.year, state.month.month - 1),
      );

  void nextMonth() => _setMonth(
        DateTime(state.month.year, state.month.month + 1),
      );

  void _setMonth(DateTime month) {
    state = SpendListUiState(
      month: month,
      monthLabel: _monthLabel(month),
      items: state.items,
      errorMessage: state.errorMessage,
    );
    _rebuild();
  }

  Future<void> refresh() async {
    _ref.invalidate(spendTransactionsModelProvider);
  }

  Future<void> delete(String id) async {
    try {
      await _ref.read(spendTransactionRepositoryProvider).delete(id);
      _ref.invalidate(spendTransactionsModelProvider);
    } catch (e) {
      state = SpendListUiState(
        month: state.month,
        monthLabel: state.monthLabel,
        items: state.items,
        errorMessage: e.toString(),
      );
    }
  }

  void clearError() {
    state = SpendListUiState(
      month: state.month,
      monthLabel: state.monthLabel,
      items: state.items,
    );
  }

  void _rebuild() {
    final async = _ref.read(spendTransactionsModelProvider);
    final categories = _ref.read(categoriesModelProvider);
    final expenses = _ref.read(expensesModelProvider);
    final settings = _ref.read(settingsViewModelProvider);
    final l10n = _ref.read(appLocalizationsProvider);
    final month = state.month;

    state = SpendListUiState(
      month: month,
      monthLabel: _monthLabel(month),
      items: async.when(
        loading: () => const AsyncValue.loading(),
        error: (e, st) => AsyncValue.error(e, st),
        data: (txs) {
          if (categories.isLoading || expenses.isLoading) {
            return const AsyncValue.loading();
          }
          if (categories.hasError) {
            return AsyncValue.error(categories.error!, StackTrace.current);
          }
          if (expenses.hasError) {
            return AsyncValue.error(expenses.error!, StackTrace.current);
          }

          final byCategory = {
            for (final c in categories.requireValue) c.id: c,
          };
          final byExpense = {
            for (final e in expenses.requireValue) e.id: e,
          };

          final monthTxs = txs
              .where((tx) => spentInMonth(tx.spentOn, month))
              .toList()
            ..sort((a, b) => b.spentOn.compareTo(a.spentOn));

          return AsyncValue.data(
            monthTxs.map((tx) {
              final category = byCategory[tx.categoryId];
              final expense = tx.expenseId == null
                  ? null
                  : byExpense[tx.expenseId!];
              final categoryLabel = _categoryLabel(category, byCategory);
              final dateLabel =
                  '${tx.spentOn.year}-'
                  '${tx.spentOn.month.toString().padLeft(2, '0')}-'
                  '${tx.spentOn.day.toString().padLeft(2, '0')}';
              final title = expense?.name ??
                  (tx.notes?.trim().isNotEmpty == true
                      ? tx.notes!.trim()
                      : l10n.spendEntry);
              var subtitle =
                  '$dateLabel · $categoryLabel · ${settings.money(tx.amount)}';
              if (expense != null &&
                  tx.notes != null &&
                  tx.notes!.trim().isNotEmpty) {
                subtitle += ' · ${tx.notes!.trim()}';
              }
              return SpendListItemUi(
                transaction: tx,
                title: title,
                subtitle: subtitle,
              );
            }).toList(),
          );
        },
      ),
    );
  }

  static String _categoryLabel(
    BudgetCategory? category,
    Map<String, BudgetCategory> byId,
  ) {
    if (category == null) return '—';
    if (category.parentId == null) return category.name;
    final parent = byId[category.parentId!];
    if (parent == null) return category.name;
    return '${parent.name} › ${category.name}';
  }
}
