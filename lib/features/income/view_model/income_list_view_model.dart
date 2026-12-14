import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../di/providers.dart';
import '../../../domain/budget_math.dart';
import '../../../domain/models/cadence.dart';
import '../../../domain/models/income_source.dart';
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

class IncomeListUiState {
  const IncomeListUiState({
    required this.items,
    this.errorMessage,
  });

  final AsyncValue<List<IncomeListItemUi>> items;
  final String? errorMessage;
}

final incomeListViewModelProvider =
    StateNotifierProvider<IncomeListViewModel, IncomeListUiState>((ref) {
  return IncomeListViewModel(ref);
});

class IncomeListViewModel extends StateNotifier<IncomeListUiState> {
  IncomeListViewModel(this._ref)
      : super(const IncomeListUiState(items: AsyncValue.loading())) {
    _ref.listen(incomesModelProvider, (previous, next) => _rebuild());
    _ref.listen(settingsViewModelProvider, (previous, next) => _rebuild());
    _ref.listen(appLocalizationsProvider, (previous, next) => _rebuild());
    _rebuild();
  }

  final Ref _ref;

  Future<void> refresh() async {
    _ref.invalidate(incomesModelProvider);
  }

  Future<void> delete(String id) async {
    try {
      await _ref.read(incomeRepositoryProvider).delete(id);
      _ref.invalidate(incomesModelProvider);
    } catch (e) {
      state = IncomeListUiState(
        items: state.items,
        errorMessage: e.toString(),
      );
    }
  }

  void clearError() {
    state = IncomeListUiState(items: state.items);
  }

  void _rebuild() {
    final async = _ref.read(incomesModelProvider);
    final settings = _ref.read(settingsViewModelProvider);
    final l10n = _ref.read(appLocalizationsProvider);
    state = IncomeListUiState(
      items: async.whenData(
        (incomes) => incomes.map((item) {
          final monthly = monthlyEquivalent(item.amount, item.cadence);
          final subtitle =
              '${item.cadence.localize(l10n)} · ${settings.money(item.amount)}'
              '${item.cadence == Cadence.monthly ? '' : ' → ${settings.money(monthly)}${l10n.perMonth}'}';
          return IncomeListItemUi(source: item, subtitle: subtitle);
        }).toList(),
      ),
    );
  }
}
