import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../di/providers.dart';
import '../../../domain/budget_math.dart';
import '../../../domain/models/cadence.dart';
import '../../../domain/models/saving_goal.dart';
import '../../../l10n/cadence_l10n.dart';
import '../../settings/view_model/settings_view_model.dart';

final savingGoalsModelProvider = FutureProvider<List<SavingGoal>>((ref) {
  return ref.watch(savingGoalRepositoryProvider).list();
});

class SavingGoalListItemUi {
  const SavingGoalListItemUi({
    required this.goal,
    required this.subtitle,
  });

  final SavingGoal goal;
  final String subtitle;
}

class SavingGoalListUiState {
  const SavingGoalListUiState({
    required this.items,
    this.errorMessage,
  });

  final AsyncValue<List<SavingGoalListItemUi>> items;
  final String? errorMessage;
}

final savingGoalListViewModelProvider =
    StateNotifierProvider<SavingGoalListViewModel, SavingGoalListUiState>((ref) {
  return SavingGoalListViewModel(ref);
});

class SavingGoalListViewModel extends StateNotifier<SavingGoalListUiState> {
  SavingGoalListViewModel(this._ref)
      : super(const SavingGoalListUiState(items: AsyncValue.loading())) {
    _ref.listen(savingGoalsModelProvider, (previous, next) => _rebuild());
    _ref.listen(settingsViewModelProvider, (previous, next) => _rebuild());
    _ref.listen(appLocalizationsProvider, (previous, next) => _rebuild());
    _rebuild();
  }

  final Ref _ref;

  Future<void> refresh() async {
    _ref.invalidate(savingGoalsModelProvider);
  }

  Future<void> delete(String id) async {
    try {
      await _ref.read(savingGoalRepositoryProvider).delete(id);
      _ref.invalidate(savingGoalsModelProvider);
    } catch (e) {
      state = SavingGoalListUiState(
        items: state.items,
        errorMessage: e.toString(),
      );
    }
  }

  void clearError() {
    state = SavingGoalListUiState(items: state.items);
  }

  void _rebuild() {
    final async = _ref.read(savingGoalsModelProvider);
    final settings = _ref.read(settingsViewModelProvider);
    final l10n = _ref.read(appLocalizationsProvider);
    state = SavingGoalListUiState(
      items: async.whenData(
        (goals) => goals.map((goal) {
          final monthly = monthlyEquivalent(goal.periodicAmount, goal.cadence);
          var subtitle =
              '${goal.cadence.localize(l10n)} · ${settings.money(goal.periodicAmount)}'
              '${goal.cadence == Cadence.monthly ? '' : ' → ${settings.money(monthly)}${l10n.perMonth}'}';
          if (goal.targetAmount != null) {
            subtitle += ' · ${l10n.savingGoalTarget(settings.money(goal.targetAmount!))}';
          }
          return SavingGoalListItemUi(goal: goal, subtitle: subtitle);
        }).toList(),
      ),
    );
  }
}