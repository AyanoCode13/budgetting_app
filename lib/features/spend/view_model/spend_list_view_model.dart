import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../di/providers.dart';
import '../../../domain/budget_math.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/spend_transaction.dart';
import '../../home/view_model/home_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';
import 'spend_transactions_controller.dart';

class SpendListItemUi {
  const SpendListItemUi({
    required this.transaction,
    required this.title,
    required this.subtitle,
    this.isPending = false,
  });

  final SpendTransaction transaction;
  final String title;
  final String subtitle;
  final bool isPending;
}

class SpendListUiState {
  const SpendListUiState({
    required this.month,
    required this.monthLabel,
    required this.items,
    this.query = '',
    this.errorMessage,
    this.undoMessage,
  });

  final DateTime month;
  final String monthLabel;
  final String query;
  final AsyncValue<List<SpendListItemUi>> items;
  final String? errorMessage;
  final String? undoMessage;
}

class _PendingSpendDeletion {
  const _PendingSpendDeletion({
    required this.transaction,
    required this.wasPending,
    required this.label,
  });

  final SpendTransaction transaction;
  final bool wasPending;
  final String label;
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
    _ref.listen(spendTransactionsControllerProvider, (previous, next) {
      _rebuild();
    });
    _ref.listen(categoriesModelProvider, (previous, next) => _rebuild());
    _ref.listen(expensesModelProvider, (previous, next) => _rebuild());
    _ref.listen(settingsViewModelProvider, (previous, next) => _rebuild());
    _ref.listen(appLocalizationsProvider, (previous, next) => _rebuild());
    _rebuild();
  }

  final Ref _ref;
  _PendingSpendDeletion? _pendingDeletion;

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

  void setQuery(String value) {
    state = SpendListUiState(
      month: state.month,
      monthLabel: state.monthLabel,
      query: value,
      items: state.items,
      errorMessage: state.errorMessage,
      undoMessage: state.undoMessage,
    );
    _rebuild();
  }

  void _setMonth(DateTime month) {
    state = SpendListUiState(
      month: month,
      monthLabel: _monthLabel(month),
      query: state.query,
      items: state.items,
      errorMessage: state.errorMessage,
      undoMessage: state.undoMessage,
    );
    _rebuild();
  }

  Future<void> refresh() async {
    await _ref.read(spendTransactionsControllerProvider.notifier).refresh();
  }

  /// Deletes immediately; call [undoDelete] from the snackbar action.
  Future<bool> delete(String id) async {
    final l10n = _ref.read(appLocalizationsProvider);
    final spendState = _ref.read(spendTransactionsControllerProvider);
    SpendTransaction? target;
    for (final tx in spendState.transactions) {
      if (tx.id == id) {
        target = tx;
        break;
      }
    }
    if (target == null) return false;

    final wasPending = spendState.isPending(id);
    final label = _deleteLabel(target);

    try {
      await _ref.read(spendTransactionsControllerProvider.notifier).delete(id);
      _pendingDeletion = _PendingSpendDeletion(
        transaction: target,
        wasPending: wasPending,
        label: label,
      );
      state = SpendListUiState(
        month: state.month,
        monthLabel: state.monthLabel,
        query: state.query,
        items: state.items,
        undoMessage: l10n.itemDeleted(label),
      );
      return true;
    } catch (e) {
      _pendingDeletion = null;
      state = SpendListUiState(
        month: state.month,
        monthLabel: state.monthLabel,
        query: state.query,
        items: state.items,
        errorMessage: l10n.couldNotDelete(e.toString()),
      );
      return false;
    }
  }

  Future<void> undoDelete() async {
    final pending = _pendingDeletion;
    if (pending == null) return;
    _pendingDeletion = null;
    try {
      await _ref.read(spendTransactionsControllerProvider.notifier).restore(
            pending.transaction,
            wasPending: pending.wasPending,
          );
    } catch (e) {
      state = SpendListUiState(
        month: state.month,
        monthLabel: state.monthLabel,
        query: state.query,
        items: state.items,
        errorMessage: e.toString(),
      );
    }
  }

  void clearPendingDeletion() {
    final pending = _pendingDeletion;
    _pendingDeletion = null;
    final path = pending?.transaction.receiptPath;
    if (path != null && path.isNotEmpty) {
      // Fire-and-forget; snackbar already closed.
      _ref.read(receiptStoreProvider).delete(path);
    }
  }

  void clearError() {
    state = SpendListUiState(
      month: state.month,
      monthLabel: state.monthLabel,
      query: state.query,
      items: state.items,
      undoMessage: state.undoMessage,
    );
  }

  void clearUndoMessage() {
    state = SpendListUiState(
      month: state.month,
      monthLabel: state.monthLabel,
      query: state.query,
      items: state.items,
      errorMessage: state.errorMessage,
    );
  }

  String _deleteLabel(SpendTransaction tx) {
    final l10n = _ref.read(appLocalizationsProvider);
    final expenses = _ref.read(expensesModelProvider).valueOrNull ?? const [];
    for (final e in expenses) {
      if (e.id == tx.expenseId) return e.name;
    }
    final notes = tx.notes?.trim();
    if (notes != null && notes.isNotEmpty) return notes;
    return l10n.spendEntry;
  }

  void _rebuild() {
    final spendState = _ref.read(spendTransactionsControllerProvider);
    final async = spendState.asAsync;
    final categories = _ref.read(categoriesModelProvider);
    final expenses = _ref.read(expensesModelProvider);
    final settings = _ref.read(settingsViewModelProvider);
    final l10n = _ref.read(appLocalizationsProvider);
    final month = state.month;
    final query = state.query.trim().toLowerCase();
    final errorMessage = state.errorMessage;
    final undoMessage = state.undoMessage;

    state = SpendListUiState(
      month: month,
      monthLabel: _monthLabel(month),
      query: state.query,
      errorMessage: errorMessage,
      undoMessage: undoMessage,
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

          final items = monthTxs.map((tx) {
            final category = byCategory[tx.categoryId];
            final expense =
                tx.expenseId == null ? null : byExpense[tx.expenseId!];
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
              isPending: spendState.isPending(tx.id),
            );
          }).where((item) {
            if (query.isEmpty) return true;
            final haystack = [
              item.title,
              item.subtitle,
              item.transaction.notes ?? '',
            ].join(' ').toLowerCase();
            return haystack.contains(query);
          }).toList();

          return AsyncValue.data(items);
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
