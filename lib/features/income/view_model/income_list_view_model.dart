import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../di/providers.dart';
import '../../../domain/budget_math.dart';
import '../../../domain/models/cadence.dart';
import '../../../domain/models/income_category.dart';
import '../../../domain/models/income_source.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/cadence_l10n.dart';
import '../../home/view_model/home_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';

class IncomeListItemUi {
  const IncomeListItemUi({
    required this.source,
    required this.subtitle,
  });

  final IncomeSource source;
  final String subtitle;
}

class IncomeGroupUi {
  const IncomeGroupUi({
    required this.title,
    required this.items,
  });

  final String title;
  final List<IncomeListItemUi> items;
}

class IncomeListUiState {
  const IncomeListUiState({
    required this.groups,
    required this.categories,
    this.errorMessage,
    this.undoMessage,
  });

  final AsyncValue<List<IncomeGroupUi>> groups;
  final List<IncomeCategory> categories;
  final String? errorMessage;
  final String? undoMessage;

  bool get hasCategories => categories.isNotEmpty;
}

final incomeListViewModelProvider =
    StateNotifierProvider<IncomeListViewModel, IncomeListUiState>((ref) {
  return IncomeListViewModel(ref);
});

class IncomeListViewModel extends StateNotifier<IncomeListUiState> {
  IncomeListViewModel(this._ref)
      : super(
          const IncomeListUiState(
            groups: AsyncValue.loading(),
            categories: [],
          ),
        ) {
    _ref.listen(incomesModelProvider, (previous, next) => _rebuild());
    _ref.listen(incomeCategoriesModelProvider, (previous, next) => _rebuild());
    _ref.listen(settingsViewModelProvider, (previous, next) => _rebuild());
    _ref.listen(appLocalizationsProvider, (previous, next) => _rebuild());
    _rebuild();
  }

  final Ref _ref;
  IncomeSource? _pendingDeletion;

  Future<void> refresh() async {
    _ref.invalidate(incomesModelProvider);
    _ref.invalidate(incomeCategoriesModelProvider);
  }

  /// Deletes immediately; call [undoDelete] from the snackbar action.
  Future<bool> delete(String id) async {
    final l10n = _ref.read(appLocalizationsProvider);
    final incomes = _ref.read(incomesModelProvider).valueOrNull ?? const [];
    IncomeSource? target;
    for (final s in incomes) {
      if (s.id == id) {
        target = s;
        break;
      }
    }
    if (target == null) return false;

    try {
      await _ref.read(incomeRepositoryProvider).delete(id);
      _pendingDeletion = target;
      _ref.invalidate(incomesModelProvider);
      state = IncomeListUiState(
        groups: state.groups,
        categories: state.categories,
        undoMessage: l10n.itemDeleted(target.name),
      );
      return true;
    } catch (e) {
      _pendingDeletion = null;
      state = IncomeListUiState(
        groups: state.groups,
        categories: state.categories,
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
      await _ref.read(incomeRepositoryProvider).restore(pending);
      _ref.invalidate(incomesModelProvider);
    } catch (e) {
      state = IncomeListUiState(
        groups: state.groups,
        categories: state.categories,
        errorMessage: e.toString(),
      );
    }
  }

  void clearPendingDeletion() {
    _pendingDeletion = null;
  }

  void clearError() {
    state = IncomeListUiState(
      groups: state.groups,
      categories: state.categories,
      undoMessage: state.undoMessage,
    );
  }

  void clearUndoMessage() {
    state = IncomeListUiState(
      groups: state.groups,
      categories: state.categories,
      errorMessage: state.errorMessage,
    );
  }

  void _rebuild() {
    final incomesAsync = _ref.read(incomesModelProvider);
    final categoriesAsync = _ref.read(incomeCategoriesModelProvider);
    final categories = categoriesAsync.valueOrNull ?? const <IncomeCategory>[];
    final settings = _ref.read(settingsViewModelProvider);
    final l10n = _ref.read(appLocalizationsProvider);
    final errorMessage = state.errorMessage;
    final undoMessage = state.undoMessage;

    if (incomesAsync.isLoading || categoriesAsync.isLoading) {
      state = IncomeListUiState(
        groups: const AsyncValue.loading(),
        categories: categories,
        errorMessage: errorMessage,
        undoMessage: undoMessage,
      );
      return;
    }
    if (incomesAsync.hasError) {
      state = IncomeListUiState(
        groups: AsyncValue.error(incomesAsync.error!, StackTrace.current),
        categories: categories,
        errorMessage: errorMessage,
        undoMessage: undoMessage,
      );
      return;
    }
    if (categoriesAsync.hasError) {
      state = IncomeListUiState(
        groups: AsyncValue.error(categoriesAsync.error!, StackTrace.current),
        categories: categories,
        errorMessage: errorMessage,
        undoMessage: undoMessage,
      );
      return;
    }

    state = IncomeListUiState(
      groups: AsyncValue.data(
        _group(
          incomesAsync.requireValue,
          categories,
          settings: settings,
          l10n: l10n,
        ),
      ),
      categories: categories,
      errorMessage: errorMessage,
      undoMessage: undoMessage,
    );
  }

  static List<IncomeGroupUi> _group(
    List<IncomeSource> incomes,
    List<IncomeCategory> categories, {
    required SettingsUiState settings,
    required AppLocalizations l10n,
  }) {
    final byId = {for (final c in categories) c.id: c};
    final grouped = <String, List<IncomeSource>>{};
    for (final income in incomes) {
      final key = income.categoryId ?? 'uncategorized';
      grouped.putIfAbsent(key, () => []).add(income);
    }

    final keys = grouped.keys.toList()
      ..sort((a, b) {
        final an = byId[a]?.name ?? l10n.uncategorized;
        final bn = byId[b]?.name ?? l10n.uncategorized;
        return an.compareTo(bn);
      });

    return keys.map((key) {
      final items = grouped[key]!.map((item) {
        final monthly = monthlyEquivalent(item.amount, item.cadence);
        final subtitle =
            '${item.cadence.localize(l10n)} · ${settings.money(item.amount)}'
            '${item.cadence == Cadence.monthly ? '' : ' → ${settings.money(monthly)}${l10n.perMonth}'}';
        return IncomeListItemUi(source: item, subtitle: subtitle);
      }).toList();

      return IncomeGroupUi(
        title: byId[key]?.name ?? l10n.uncategorized,
        items: items,
      );
    }).toList();
  }
}
