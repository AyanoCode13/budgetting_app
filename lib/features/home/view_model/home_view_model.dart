import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../data/cache/cached_list_loader.dart';
import '../../../data/cache/entity_list_cache.dart';
import '../../../data/widgets/left_to_spend_widget.dart';
import '../../../di/providers.dart';
import '../../../domain/budget_math.dart';
import '../../../domain/chart_data.dart';
import '../../../domain/models/budget_summary.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/income_category.dart';
import '../../../domain/models/income_source.dart';
import '../../../domain/reminder_math.dart';
import '../../savings/view_model/saving_goal_list_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';
import '../../spend/view_model/spend_transactions_controller.dart';

final _incomesProvider = FutureProvider<List<IncomeSource>>((ref) async {
  keepAliveWithSoftTtl(ref);
  final cache = ref.read(entityListCacheProvider);
  return loadCachedList<IncomeSource>(
    fetch: () => ref.read(incomeRepositoryProvider).list(),
    loadSnapshot: () =>
        cache.load(EntityCacheKeys.incomes, IncomeSource.fromJson),
    saveSnapshot: (items) => cache.save(
      EntityCacheKeys.incomes,
      items,
      (e) => e.toCacheJson(),
    ),
  );
});

final _categoriesProvider = FutureProvider<List<BudgetCategory>>((ref) async {
  keepAliveWithSoftTtl(ref);
  final cache = ref.read(entityListCacheProvider);
  return loadCachedList<BudgetCategory>(
    fetch: () async {
      final repo = ref.read(categoryRepositoryProvider);
      try {
        await repo.seedDefaultsIfNeeded();
      } catch (_) {
        // Offline: still try list/snapshot below.
      }
      return repo.list();
    },
    loadSnapshot: () =>
        cache.load(EntityCacheKeys.categories, BudgetCategory.fromJson),
    saveSnapshot: (items) => cache.save(
      EntityCacheKeys.categories,
      items,
      (e) => e.toCacheJson(),
    ),
  );
});

final _incomeCategoriesProvider =
    FutureProvider<List<IncomeCategory>>((ref) async {
  keepAliveWithSoftTtl(ref);
  final cache = ref.read(entityListCacheProvider);
  return loadCachedList<IncomeCategory>(
    fetch: () async {
      final repo = ref.read(incomeCategoryRepositoryProvider);
      try {
        await repo.seedDefaultsIfNeeded();
      } catch (_) {}
      return repo.list();
    },
    loadSnapshot: () => cache.load(
      EntityCacheKeys.incomeCategories,
      IncomeCategory.fromJson,
    ),
    saveSnapshot: (items) => cache.save(
      EntityCacheKeys.incomeCategories,
      items,
      (e) => e.toCacheJson(),
    ),
  );
});

final _expensesProvider = FutureProvider<List<Expense>>((ref) async {
  keepAliveWithSoftTtl(ref);
  final cache = ref.read(entityListCacheProvider);
  return loadCachedList<Expense>(
    fetch: () => ref.read(expenseRepositoryProvider).list(),
    loadSnapshot: () =>
        cache.load(EntityCacheKeys.expenses, Expense.fromJson),
    saveSnapshot: (items) => cache.save(
      EntityCacheKeys.expenses,
      items,
      (e) => e.toCacheJson(),
    ),
  );
});

/// Shared model streams used by feature ViewModels.
final incomesModelProvider = _incomesProvider;
final categoriesModelProvider = _categoriesProvider;
final incomeCategoriesModelProvider = _incomeCategoriesProvider;
final expensesModelProvider = _expensesProvider;

class HomeUiState {
  const HomeUiState({
    required this.month,
    required this.monthLabel,
    required this.summary,
    this.dueSoon = const [],
    this.spendTrend = const [],
  });

  final DateTime month;
  final String monthLabel;
  final AsyncValue<BudgetSummary> summary;
  final List<DueSoonItem> dueSoon;
  final List<MonthTrendPoint> spendTrend;
}

final homeViewModelProvider =
    StateNotifierProvider<HomeViewModel, HomeUiState>((ref) {
  return HomeViewModel(ref);
});

class HomeViewModel extends StateNotifier<HomeUiState> {
  HomeViewModel(this._ref)
      : super(
          HomeUiState(
            month: _currentMonth(),
            monthLabel: DateFormat.yMMMM().format(_currentMonth()),
            summary: const AsyncValue.loading(),
          ),
        ) {
    _ref.listen<AsyncValue<List<IncomeSource>>>(_incomesProvider,
        (previous, next) {
      _recompute();
    });
    _ref.listen<AsyncValue<List<Expense>>>(_expensesProvider, (previous, next) {
      _recompute();
    });
    _ref.listen<AsyncValue<List<BudgetCategory>>>(_categoriesProvider,
        (previous, next) {
      _recompute();
    });
    _ref.listen(settingsViewModelProvider, (previous, next) {
      _recompute();
    });
    _ref.listen(savingGoalsModelProvider, (previous, next) {
      _recompute();
    });
    _ref.listen(spendTransactionsControllerProvider, (previous, next) {
      _recompute();
    });
    _recompute();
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

  Future<void> refresh() async {
    _ref.invalidate(_incomesProvider);
    _ref.invalidate(_expensesProvider);
    _ref.invalidate(_categoriesProvider);
    _ref.invalidate(savingGoalsModelProvider);
    await _ref.read(spendTransactionsControllerProvider.notifier).refresh();
  }

  void _setMonth(DateTime month) {
    state = HomeUiState(
      month: month,
      monthLabel: _monthLabel(month),
      summary: state.summary,
      dueSoon: state.dueSoon,
      spendTrend: state.spendTrend,
    );
    _recompute();
  }

  void _recompute() {
    final incomes = _ref.read(_incomesProvider);
    final expenses = _ref.read(_expensesProvider);
    final categories = _ref.read(_categoriesProvider);
    final savingGoals = _ref.read(savingGoalsModelProvider);
    final transactions =
        _ref.read(spendTransactionsControllerProvider).asAsync;

    AsyncValue<BudgetSummary> summary;
    var dueSoonItems = const <DueSoonItem>[];
    var trend = const <MonthTrendPoint>[];

    if (incomes.isLoading ||
        expenses.isLoading ||
        categories.isLoading ||
        savingGoals.isLoading ||
        transactions.isLoading) {
      summary = const AsyncValue.loading();
    } else if (incomes.hasError) {
      summary = AsyncValue.error(incomes.error!, StackTrace.current);
    } else if (expenses.hasError) {
      summary = AsyncValue.error(expenses.error!, StackTrace.current);
    } else if (categories.hasError) {
      summary = AsyncValue.error(categories.error!, StackTrace.current);
    } else if (savingGoals.hasError) {
      summary = AsyncValue.error(savingGoals.error!, StackTrace.current);
    } else if (transactions.hasError) {
      summary = AsyncValue.error(transactions.error!, StackTrace.current);
    } else {
      final expenseList = expenses.requireValue;
      final incomeList = incomes.requireValue;
      final categoryList = categories.requireValue;
      final goals = savingGoals.requireValue;
      final txList = transactions.requireValue;
      final settings = _ref.read(settingsViewModelProvider);
      final rolloverUsesActuals = settings.budgetRolloverUsesActuals;
      summary = AsyncValue.data(
        buildBudgetSummary(
          incomes: incomeList,
          expenses: expenseList,
          categories: categoryList,
          savingGoals: goals,
          transactions: txList,
          rolloverUsesActuals: rolloverUsesActuals,
          month: state.month,
        ),
      );
      dueSoonItems = dueSoon(
        expenseList,
        DateTime.now(),
        transactions: txList,
      );
      trend = buildSpendTrend(
        incomes: incomeList,
        expenses: expenseList,
        categories: categoryList,
        savingGoals: goals,
        transactions: txList,
        rolloverUsesActuals: rolloverUsesActuals,
        endMonth: state.month,
      );
      final current = summary.requireValue;
      final l10n = _ref.read(appLocalizationsProvider);
      unawaited(
        LeftToSpendWidgetSync.update(
          formattedAmount: settings.money(current.remaining),
          label: l10n.leftToSpend,
          monthLabel: _monthLabel(state.month),
        ),
      );
    }

    state = HomeUiState(
      month: state.month,
      monthLabel: _monthLabel(state.month),
      summary: summary,
      dueSoon: dueSoonItems,
      spendTrend: trend,
    );
  }
}
