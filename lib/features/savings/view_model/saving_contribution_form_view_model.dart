import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../di/providers.dart';
import '../../../domain/models/saving_contribution.dart';
import '../../../domain/models/saving_goal.dart';
import '../../settings/view_model/settings_view_model.dart';
import 'saving_goal_list_view_model.dart';

class SavingContributionFormArgs {
  const SavingContributionFormArgs({
    required this.goal,
    this.existing,
  });

  final SavingGoal goal;
  final SavingContribution? existing;

  @override
  bool operator ==(Object other) =>
      other is SavingContributionFormArgs &&
      other.goal.id == goal.id &&
      other.existing?.id == existing?.id;

  @override
  int get hashCode => Object.hash(goal.id, existing?.id);
}

class SavingContributionFormUiState {
  const SavingContributionFormUiState({
    required this.amountText,
    required this.contributedOn,
    required this.isEditing,
    this.notes = '',
    this.isSaving = false,
    this.errorMessage,
  });

  final String amountText;
  final DateTime contributedOn;
  final String notes;
  final bool isEditing;
  final bool isSaving;
  final String? errorMessage;

  SavingContributionFormUiState copyWith({
    String? amountText,
    DateTime? contributedOn,
    String? notes,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SavingContributionFormUiState(
      amountText: amountText ?? this.amountText,
      contributedOn: contributedOn ?? this.contributedOn,
      notes: notes ?? this.notes,
      isEditing: isEditing,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final savingContributionFormViewModelProvider = StateNotifierProvider
    .autoDispose
    .family<SavingContributionFormViewModel, SavingContributionFormUiState,
        SavingContributionFormArgs>(
  (ref, args) => SavingContributionFormViewModel(ref, args),
);

class SavingContributionFormViewModel
    extends StateNotifier<SavingContributionFormUiState> {
  SavingContributionFormViewModel(this._ref, SavingContributionFormArgs args)
      : _goal = args.goal,
        _existing = args.existing,
        super(
          SavingContributionFormUiState(
            amountText: args.existing == null
                ? args.goal.periodicAmount.toStringAsFixed(2)
                : args.existing!.amount.toStringAsFixed(2),
            contributedOn: args.existing?.contributedOn ?? DateTime.now(),
            notes: args.existing?.notes ?? '',
            isEditing: args.existing != null,
          ),
        );

  final Ref _ref;
  final SavingGoal _goal;
  final SavingContribution? _existing;

  void setAmountText(String value) =>
      state = state.copyWith(amountText: value);

  void setContributedOn(DateTime value) =>
      state = state.copyWith(contributedOn: value);

  void setNotes(String value) => state = state.copyWith(notes: value);

  Future<bool> save() async {
    final l10n = _ref.read(appLocalizationsProvider);
    final amount = double.tryParse(state.amountText);
    if (amount == null) {
      state = state.copyWith(errorMessage: l10n.amountInvalid);
      return false;
    }
    if (amount < 0) {
      state = state.copyWith(errorMessage: l10n.amountNegative);
      return false;
    }

    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final repo = _ref.read(savingContributionRepositoryProvider);
      if (_existing == null) {
        await repo.create(
          goalId: _goal.id,
          amount: amount,
          contributedOn: state.contributedOn,
          notes: state.notes.trim().isEmpty ? null : state.notes.trim(),
        );
      } else {
        await repo.update(
          _existing.copyWith(
            amount: amount,
            contributedOn: state.contributedOn,
            notes: state.notes.trim().isEmpty ? null : state.notes.trim(),
            clearNotes: state.notes.trim().isEmpty,
          ),
        );
      }
      _ref.invalidate(savingContributionsModelProvider);
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
      return false;
    }
  }
}
