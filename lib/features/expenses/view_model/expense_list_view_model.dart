import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/notifications/reminder_scheduler.dart';
import '../../../di/providers.dart';
import '../../../domain/budget_math.dart';
import '../../../domain/models/cadence.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/spend_transaction.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/cadence_l10n.dart';
import '../../home/view_model/home_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';
import '../../spend/view_model/spend_transactions_controller.dart';

class ExpenseListItemUi {
  const ExpenseListItemUi({
    required this.expense,
    required this.subtitle,
    this.goalLabel,
    this.progressLabel,
    this.progressRatio,
  });

  final Expense expense;
  final String subtitle;
  final String? goalLabel;
  final String? progressLabel;
  final double? progressRatio;
}

class ExpenseGroupUi {
  const ExpenseGroupUi({required this.title, required this.items});

  final String title;
  final List<ExpenseListItemUi> items;
}

class ExpenseListUiState {
  const ExpenseListUiState({
    required this.groups,
    required this.categories,
    this.query = '',
    this.errorMessage,
    this.undoMessage,
  });

  final AsyncValue<List<ExpenseGroupUi>> groups;
  final List<BudgetCategory> categories;
  final String query;
  final String? errorMessage;
  final String? undoMessage;

  bool get hasCategories => categories.isNotEmpty;
}

final expenseListViewModelProvider =
    StateNotifierProvider<ExpenseListViewModel, ExpenseListUiState>((ref) {
      return ExpenseListViewModel(ref);
    });

class ExpenseListViewModel extends StateNotifier<ExpenseListUiState> {
  ExpenseListViewModel(this._ref)
    : super(
        const ExpenseListUiState(groups: AsyncValue.loading(), categories: []),
      ) {
    _ref.listen(expensesModelProvider, (previous, next) => _rebuild());
    _ref.listen(categoriesModelProvider, (previous, next) => _rebuild());
    _ref.listen(
      spendTransactionsControllerProvider,
      (previous, next) => _rebuild(),
    );
    _ref.listen(settingsViewModelProvider, (previous, next) => _rebuild());
    _ref.listen(appLocalizationsProvider, (previous, next) => _rebuild());
    _rebuild();
  }

  final Ref _ref;
  Expense? _pendingDeletion;

  /// Receipt relative paths to remove after snackbar dismiss (not on Undo).
  List<String> _pendingReceiptPaths = const [];

  void setQuery(String value) {
    state = ExpenseListUiState(
      groups: state.groups,
      categories: state.categories,
      query: value,
      errorMessage: state.errorMessage,
      undoMessage: state.undoMessage,
    );
    _rebuild();
  }

  Future<void> refresh() async {
    _ref.invalidate(expensesModelProvider);
    _ref.invalidate(categoriesModelProvider);
  }

  /// Deletes immediately; call [undoDelete] from the snackbar action.
  Future<bool> delete(String id) async {
    final l10n = _ref.read(appLocalizationsProvider);
    final expenses = _ref.read(expensesModelProvider).valueOrNull ?? const [];
    Expense? target;
    for (final e in expenses) {
      if (e.id == id) {
        target = e;
        break;
      }
    }
    if (target == null) return false;

    // Capture receipt paths before FK SET NULL clears expense_id on spends.
    final linkedReceipts = _ref
        .read(spendTransactionsControllerProvider)
        .transactions
        .where((tx) => tx.expenseId == id)
        .map((tx) => tx.receiptPath)
        .whereType<String>()
        .where((p) => p.isNotEmpty)
        .toList();

    try {
      await _ref.read(expenseRepositoryProvider).delete(id);
      _pendingDeletion = target;
      _pendingReceiptPaths = linkedReceipts;
      _ref.invalidate(expensesModelProvider);
      await _ref.read(reminderSchedulerProvider).rescheduleAll();
      state = ExpenseListUiState(
        groups: state.groups,
        categories: state.categories,
        query: state.query,
        undoMessage: l10n.itemDeleted(target.name),
      );
      return true;
    } catch (e) {
      _pendingDeletion = null;
      _pendingReceiptPaths = const [];
      state = ExpenseListUiState(
        groups: state.groups,
        categories: state.categories,
        query: state.query,
        errorMessage: l10n.couldNotDelete(e.toString()),
      );
      return false;
    }
  }

  Future<void> undoDelete() async {
    final pending = _pendingDeletion;
    if (pending == null) return;
    _pendingDeletion = null;
    _pendingReceiptPaths = const [];
    try {
      await _ref.read(expenseRepositoryProvider).restore(pending);
      _ref.invalidate(expensesModelProvider);
      await _ref.read(reminderSchedulerProvider).rescheduleAll();
    } catch (e) {
      state = ExpenseListUiState(
        groups: state.groups,
        categories: state.categories,
        query: state.query,
        errorMessage: e.toString(),
      );
    }
  }

  void clearPendingDeletion() {
    final paths = _pendingReceiptPaths;
    _pendingDeletion = null;
    _pendingReceiptPaths = const [];
    if (paths.isNotEmpty) {
      _ref
          .read(spendTransactionsControllerProvider.notifier)
          .deleteReceiptFiles(paths);
    }
  }

  void clearError() {
    state = ExpenseListUiState(
      groups: state.groups,
      categories: state.categories,
      query: state.query,
      undoMessage: state.undoMessage,
    );
  }

  void clearUndoMessage() {
    state = ExpenseListUiState(
      groups: state.groups,
      categories: state.categories,
      query: state.query,
      errorMessage: state.errorMessage,
    );
  }

  void _rebuild() {
    final expensesAsync = _ref.read(expensesModelProvider);
    final categoriesAsync = _ref.read(categoriesModelProvider);
    final categories = categoriesAsync.valueOrNull ?? const <BudgetCategory>[];
    final settings = _ref.read(settingsViewModelProvider);
    final l10n = _ref.read(appLocalizationsProvider);
    final query = state.query;
    final errorMessage = state.errorMessage;
    final undoMessage = state.undoMessage;

    if (expensesAsync.isLoading || categoriesAsync.isLoading) {
      state = ExpenseListUiState(
        groups: const AsyncValue.loading(),
        categories: categories,
        query: query,
        errorMessage: errorMessage,
        undoMessage: undoMessage,
      );
      return;
    }
    if (expensesAsync.hasError) {
      state = ExpenseListUiState(
        groups: AsyncValue.error(expensesAsync.error!, StackTrace.current),
        categories: categories,
        query: query,
        errorMessage: errorMessage,
        undoMessage: undoMessage,
      );
      return;
    }
    if (categoriesAsync.hasError) {
      state = ExpenseListUiState(
        groups: AsyncValue.error(categoriesAsync.error!, StackTrace.current),
        categories: categories,
        query: query,
        errorMessage: errorMessage,
        undoMessage: undoMessage,
      );
      return;
    }

    state = ExpenseListUiState(
      groups: AsyncValue.data(
        _group(
          expensesAsync.requireValue,
          categories,
          transactions: _ref
              .read(spendTransactionsControllerProvider)
              .transactions,
          settings: settings,
          l10n: l10n,
          query: query,
        ),
      ),
      categories: categories,
      query: query,
      errorMessage: errorMessage,
      undoMessage: undoMessage,
    );
  }

  static List<ExpenseGroupUi> _group(
    List<Expense> expenses,
    List<BudgetCategory> categories, {
    required List<SpendTransaction> transactions,
    required SettingsUiState settings,
    required AppLocalizations l10n,
    String query = '',
  }) {
    final needle = query.trim().toLowerCase();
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

    final groups = <ExpenseGroupUi>[];
    for (final topId in keys) {
      final groupTitle = byId[topId]?.name ?? 'Other';
      final items = <ExpenseListItemUi>[];
      for (final item in grouped[topId]!) {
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
        final saved = expenseSavedTotal(
          expenseId: item.id,
          transactions: transactions,
        );
        final showSavingsGoal =
            cat != null &&
            categoryIsSavings(cat, byId) &&
            item.goalAmount != null;
        final percent = showSavingsGoal
            ? savingsCompletePercent(saved: saved, goalAmount: item.goalAmount)
            : null;
        final ratio = showSavingsGoal
            ? savingProgressRatio(
                contributed: saved,
                targetAmount: item.goalAmount,
              )
            : null;
        final goalLabel = showSavingsGoal
            ? l10n.savingGoalTarget(settings.money(item.goalAmount!))
            : null;
        final progressLabel = percent == null
            ? null
            : l10n.savingsCompletePercent(percent);
        if (needle.isNotEmpty) {
          final haystack = [
            item.name,
            subtitle,
            groupTitle,
            item.notes ?? '',
            goalLabel ?? '',
            progressLabel ?? '',
          ].join(' ').toLowerCase();
          if (!haystack.contains(needle)) continue;
        }
        items.add(
          ExpenseListItemUi(
            expense: item,
            subtitle: subtitle,
            goalLabel: goalLabel,
            progressLabel: progressLabel,
            progressRatio: ratio,
          ),
        );
      }
      if (items.isEmpty) continue;
      groups.add(ExpenseGroupUi(title: groupTitle, items: items));
    }
    return groups;
  }
}
