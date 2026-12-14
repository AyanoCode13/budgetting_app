import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../di/providers.dart';
import '../../../domain/budget_math.dart';
import '../../../domain/models/budget_summary.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/income_source.dart';
import '../../settings/view_model/settings_view_model.dart';

final _incomesProvider = FutureProvider<List<IncomeSource>>((ref) {
  return ref.watch(incomeRepositoryProvider).list();
});

final _categoriesProvider = FutureProvider<List<BudgetCategory>>((ref) {
  return ref.watch(categoryRepositoryProvider).list();
});

final _expensesProvider = FutureProvider<List<Expense>>((ref) {
  return ref.watch(expenseRepositoryProvider).list();
});

/// Shared model streams used by feature ViewModels.
final incomesModelProvider = _incomesProvider;
final categoriesModelProvider = _categoriesProvider;
final expensesModelProvider = _expensesProvider;

class HomeUiState {
  const HomeUiState({
    required this.month,
    required this.monthLabel,
    required this.summary,
  });

  final DateTime month;
  final String monthLabel;
  final AsyncValue<BudgetSummary> summary;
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
  }

  void _setMonth(DateTime month) {
    state = HomeUiState(
      month: month,
      monthLabel: _monthLabel(month),
      summary: state.summary,
    );
    _recompute();
  }

  void _recompute() {
    final incomes = _ref.read(_incomesProvider);
    final expenses = _ref.read(_expensesProvider);
    final categories = _ref.read(_categoriesProvider);

    AsyncValue<BudgetSummary> summary;
    if (incomes.isLoading || expenses.isLoading || categories.isLoading) {
      summary = const AsyncValue.loading();
    } else if (incomes.hasError) {
      summary = AsyncValue.error(incomes.error!, StackTrace.current);
    } else if (expenses.hasError) {
      summary = AsyncValue.error(expenses.error!, StackTrace.current);
    } else if (categories.hasError) {
      summary = AsyncValue.error(categories.error!, StackTrace.current);
    } else {
      summary = AsyncValue.data(
        buildBudgetSummary(
          incomes: incomes.requireValue,
          expenses: expenses.requireValue,
          categories: categories.requireValue,
          month: state.month,
        ),
      );
    }

    state = HomeUiState(
      month: state.month,
      monthLabel: _monthLabel(state.month),
      summary: summary,
    );
  }
}
