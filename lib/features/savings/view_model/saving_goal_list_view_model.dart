import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/cache/cached_list_loader.dart';
import '../../../data/cache/entity_list_cache.dart';
import '../../../di/providers.dart';
import '../../../domain/budget_math.dart';
import '../../../domain/models/cadence.dart';
import '../../../domain/models/saving_contribution.dart';
import '../../../domain/models/saving_goal.dart';
import '../../../l10n/cadence_l10n.dart';
import '../../settings/view_model/settings_view_model.dart';

final savingGoalsModelProvider = FutureProvider<List<SavingGoal>>((ref) async {
  keepAliveWithSoftTtl(ref);
  final cache = ref.read(entityListCacheProvider);
  return loadCachedList<SavingGoal>(
    fetch: () => ref.read(savingGoalRepositoryProvider).list(),
    loadSnapshot: () =>
        cache.load(EntityCacheKeys.savingGoals, SavingGoal.fromJson),
    saveSnapshot: (items) =>
        cache.save(EntityCacheKeys.savingGoals, items, (e) => e.toCacheJson()),
  );
});

final savingContributionsModelProvider =
    FutureProvider<List<SavingContribution>>((ref) async {
      keepAliveWithSoftTtl(ref);
      final cache = ref.read(entityListCacheProvider);
      return loadCachedList<SavingContribution>(
        fetch: () => ref.read(savingContributionRepositoryProvider).list(),
        loadSnapshot: () => cache.load(
          EntityCacheKeys.savingContributions,
          SavingContribution.fromJson,
        ),
        saveSnapshot: (items) => cache.save(
          EntityCacheKeys.savingContributions,
          items,
          (e) => e.toCacheJson(),
        ),
      );
    });

class SavingGoalListItemUi {
  const SavingGoalListItemUi({
    required this.goal,
    required this.subtitle,
    required this.contributedTotal,
    required this.contributions,
    this.progressRatio,
    this.progressLabel,
  });

  final SavingGoal goal;
  final String subtitle;
  final double contributedTotal;
  final List<SavingContribution> contributions;

  /// 0..1+ when target is set; null otherwise.
  final double? progressRatio;
  final String? progressLabel;
}

class SavingGoalListUiState {
  const SavingGoalListUiState({
    required this.items,
    this.errorMessage,
    this.undoMessage,
  });

  final AsyncValue<List<SavingGoalListItemUi>> items;
  final String? errorMessage;
  final String? undoMessage;
}

sealed class _PendingSavingsDeletion {}

class _PendingGoalDeletion extends _PendingSavingsDeletion {
  _PendingGoalDeletion({required this.goal, required this.contributions});

  final SavingGoal goal;
  final List<SavingContribution> contributions;
}

class _PendingContributionDeletion extends _PendingSavingsDeletion {
  _PendingContributionDeletion(this.contribution);

  final SavingContribution contribution;
}

final savingGoalListViewModelProvider =
    StateNotifierProvider<SavingGoalListViewModel, SavingGoalListUiState>((
      ref,
    ) {
      return SavingGoalListViewModel(ref);
    });

class SavingGoalListViewModel extends StateNotifier<SavingGoalListUiState> {
  SavingGoalListViewModel(this._ref)
    : super(const SavingGoalListUiState(items: AsyncValue.loading())) {
    _ref.listen(savingGoalsModelProvider, (previous, next) => _rebuild());
    _ref.listen(
      savingContributionsModelProvider,
      (previous, next) => _rebuild(),
    );
    _ref.listen(settingsViewModelProvider, (previous, next) => _rebuild());
    _ref.listen(appLocalizationsProvider, (previous, next) => _rebuild());
    _rebuild();
  }

  final Ref _ref;
  _PendingSavingsDeletion? _pendingDeletion;

  Future<void> refresh() async {
    _ref.invalidate(savingGoalsModelProvider);
    _ref.invalidate(savingContributionsModelProvider);
  }

  /// Deletes goal (+ cascaded contributions); call [undoDelete] from snackbar.
  Future<bool> delete(String id) async {
    final l10n = _ref.read(appLocalizationsProvider);
    final goals = _ref.read(savingGoalsModelProvider).valueOrNull ?? const [];
    final contributions =
        _ref.read(savingContributionsModelProvider).valueOrNull ?? const [];

    SavingGoal? target;
    for (final g in goals) {
      if (g.id == id) {
        target = g;
        break;
      }
    }
    if (target == null) return false;

    final goalContributions = contributions
        .where((c) => c.goalId == id)
        .toList();

    try {
      await _ref.read(savingGoalRepositoryProvider).delete(id);
      _pendingDeletion = _PendingGoalDeletion(
        goal: target,
        contributions: goalContributions,
      );
      _ref.invalidate(savingGoalsModelProvider);
      _ref.invalidate(savingContributionsModelProvider);
      state = SavingGoalListUiState(
        items: state.items,
        undoMessage: l10n.itemDeleted(target.name),
      );
      return true;
    } catch (e) {
      _pendingDeletion = null;
      state = SavingGoalListUiState(
        items: state.items,
        errorMessage: l10n.couldNotDelete(e.toString()),
      );
      return false;
    }
  }

  /// Deletes a contribution; call [undoDelete] from snackbar.
  Future<bool> deleteContribution(String id) async {
    final l10n = _ref.read(appLocalizationsProvider);
    final contributions =
        _ref.read(savingContributionsModelProvider).valueOrNull ?? const [];

    SavingContribution? target;
    for (final c in contributions) {
      if (c.id == id) {
        target = c;
        break;
      }
    }
    if (target == null) return false;

    try {
      await _ref.read(savingContributionRepositoryProvider).delete(id);
      _pendingDeletion = _PendingContributionDeletion(target);
      _ref.invalidate(savingContributionsModelProvider);
      state = SavingGoalListUiState(
        items: state.items,
        undoMessage: l10n.contributionDeleted,
      );
      return true;
    } catch (e) {
      _pendingDeletion = null;
      state = SavingGoalListUiState(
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
      switch (pending) {
        case _PendingGoalDeletion(:final goal, :final contributions):
          await _ref.read(savingGoalRepositoryProvider).restore(goal);
          final contribRepo = _ref.read(savingContributionRepositoryProvider);
          for (final c in contributions) {
            await contribRepo.restore(c);
          }
          _ref.invalidate(savingGoalsModelProvider);
          _ref.invalidate(savingContributionsModelProvider);
        case _PendingContributionDeletion(:final contribution):
          await _ref
              .read(savingContributionRepositoryProvider)
              .restore(contribution);
          _ref.invalidate(savingContributionsModelProvider);
      }
    } catch (e) {
      state = SavingGoalListUiState(
        items: state.items,
        errorMessage: e.toString(),
      );
    }
  }

  void clearPendingDeletion() {
    _pendingDeletion = null;
  }

  void clearError() {
    state = SavingGoalListUiState(
      items: state.items,
      undoMessage: state.undoMessage,
    );
  }

  void clearUndoMessage() {
    state = SavingGoalListUiState(
      items: state.items,
      errorMessage: state.errorMessage,
    );
  }

  void _rebuild() {
    final goalsAsync = _ref.read(savingGoalsModelProvider);
    final contribAsync = _ref.read(savingContributionsModelProvider);
    final settings = _ref.read(settingsViewModelProvider);
    final l10n = _ref.read(appLocalizationsProvider);
    final errorMessage = state.errorMessage;
    final undoMessage = state.undoMessage;

    if (goalsAsync.isLoading || contribAsync.isLoading) {
      state = SavingGoalListUiState(
        items: const AsyncValue.loading(),
        errorMessage: errorMessage,
        undoMessage: undoMessage,
      );
      return;
    }
    if (goalsAsync.hasError) {
      state = SavingGoalListUiState(
        items: AsyncValue.error(goalsAsync.error!, StackTrace.current),
        errorMessage: errorMessage,
        undoMessage: undoMessage,
      );
      return;
    }
    if (contribAsync.hasError) {
      state = SavingGoalListUiState(
        items: AsyncValue.error(contribAsync.error!, StackTrace.current),
        errorMessage: errorMessage,
        undoMessage: undoMessage,
      );
      return;
    }

    final goals = goalsAsync.requireValue;
    final contributions = contribAsync.requireValue;

    state = SavingGoalListUiState(
      errorMessage: errorMessage,
      undoMessage: undoMessage,
      items: AsyncValue.data(
        goals.map((goal) {
          final monthly = monthlyEquivalent(goal.periodicAmount, goal.cadence);
          var subtitle =
              '${goal.cadence.localize(l10n)} · ${settings.money(goal.periodicAmount)}'
              '${goal.cadence == Cadence.monthly ? '' : ' → ${settings.money(monthly)}${l10n.perMonth}'}';

          final contributed = savingContributedTotal(
            goalId: goal.id,
            contributions: contributions,
          );
          final goalContributions =
              contributions.where((c) => c.goalId == goal.id).toList()
                ..sort((a, b) => b.contributedOn.compareTo(a.contributedOn));

          final ratio = savingProgressRatio(
            contributed: contributed,
            targetAmount: goal.targetAmount,
          );

          String? progressLabel;
          if (goal.targetAmount != null) {
            final pct =
                savingsCompletePercent(
                  saved: contributed,
                  goalAmount: goal.targetAmount,
                ) ??
                0;
            progressLabel =
                '${l10n.savingGoalTarget(settings.money(goal.targetAmount!))} · ${l10n.savingsCompletePercent(pct)}';
          } else if (contributed > 0) {
            progressLabel = l10n.savingContributed(settings.money(contributed));
          }

          return SavingGoalListItemUi(
            goal: goal,
            subtitle: subtitle,
            contributedTotal: contributed,
            contributions: goalContributions,
            progressRatio: ratio,
            progressLabel: progressLabel,
          );
        }).toList(),
      ),
    );
  }
}
