import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../di/providers.dart';
import '../../../domain/models/cadence.dart';
import '../../../domain/models/saving_goal.dart';
import '../../settings/view_model/settings_view_model.dart';
import 'saving_goal_list_view_model.dart';

class SavingGoalFormArgs {
  const SavingGoalFormArgs({this.existing});

  final SavingGoal? existing;

  @override
  bool operator ==(Object other) =>
      other is SavingGoalFormArgs && other.existing?.id == existing?.id;

  @override
  int get hashCode => existing?.id.hashCode ?? 0;
}

class SavingGoalFormUiState {
  const SavingGoalFormUiState({
    required this.name,
    required this.periodicAmountText,
    required this.targetAmountText,
    required this.cadence,
    required this.isEditing,
    this.targetDate,
    this.isSaving = false,
    this.errorMessage,
  });

  final String name;
  final String periodicAmountText;
  final String targetAmountText;
  final Cadence cadence;
  final DateTime? targetDate;
  final bool isEditing;
  final bool isSaving;
  final String? errorMessage;

  SavingGoalFormUiState copyWith({
    String? name,
    String? periodicAmountText,
    String? targetAmountText,
    Cadence? cadence,
    DateTime? targetDate,
    bool clearTargetDate = false,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SavingGoalFormUiState(
      name: name ?? this.name,
      periodicAmountText: periodicAmountText ?? this.periodicAmountText,
      targetAmountText: targetAmountText ?? this.targetAmountText,
      cadence: cadence ?? this.cadence,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
      isEditing: isEditing,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final savingGoalFormViewModelProvider = StateNotifierProvider.autoDispose
    .family<SavingGoalFormViewModel, SavingGoalFormUiState, SavingGoalFormArgs>(
  (ref, args) => SavingGoalFormViewModel(ref, args.existing),
);

class SavingGoalFormViewModel extends StateNotifier<SavingGoalFormUiState> {
  SavingGoalFormViewModel(this._ref, this._existing)
      : super(
          SavingGoalFormUiState(
            name: _existing?.name ?? '',
            periodicAmountText: _existing == null
                ? ''
                : _existing.periodicAmount.toStringAsFixed(2),
            targetAmountText: _existing?.targetAmount == null
                ? ''
                : _existing!.targetAmount!.toStringAsFixed(2),
            cadence: _existing?.cadence ?? Cadence.monthly,
            targetDate: _existing?.targetDate,
            isEditing: _existing != null,
          ),
        );

  final Ref _ref;
  final SavingGoal? _existing;

  void setName(String value) => state = state.copyWith(name: value);
  void setPeriodicAmountText(String value) =>
      state = state.copyWith(periodicAmountText: value);
  void setTargetAmountText(String value) =>
      state = state.copyWith(targetAmountText: value);
  void setCadence(Cadence value) => state = state.copyWith(cadence: value);
  void setTargetDate(DateTime? value) => state = state.copyWith(
        targetDate: value,
        clearTargetDate: value == null,
      );

  String? validateName(String? value) {
    final l10n = _ref.read(appLocalizationsProvider);
    return (value == null || value.trim().isEmpty) ? l10n.required : null;
  }

  String? validatePeriodicAmount(String? value) {
    final l10n = _ref.read(appLocalizationsProvider);
    final parsed = double.tryParse(value ?? '');
    if (parsed == null) return l10n.amountInvalid;
    if (parsed < 0) return l10n.amountNegative;
    return null;
  }

  String? validateTargetAmount(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final l10n = _ref.read(appLocalizationsProvider);
    final parsed = double.tryParse(value);
    if (parsed == null) return l10n.amountInvalid;
    if (parsed < 0) return l10n.amountNegative;
    return null;
  }

  Future<bool> save() async {
    final l10n = _ref.read(appLocalizationsProvider);
    final periodic = double.tryParse(state.periodicAmountText);
    if (periodic == null) {
      state = state.copyWith(errorMessage: l10n.amountInvalid);
      return false;
    }

    final targetRaw = state.targetAmountText.trim();
    final double? target =
        targetRaw.isEmpty ? null : double.tryParse(targetRaw);
    if (targetRaw.isNotEmpty && target == null) {
      state = state.copyWith(errorMessage: l10n.amountInvalid);
      return false;
    }

    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final repo = _ref.read(savingGoalRepositoryProvider);
      if (_existing == null) {
        await repo.create(
          name: state.name.trim(),
          targetAmount: target,
          periodicAmount: periodic,
          cadence: state.cadence.apiValue,
          targetDate: state.targetDate,
        );
      } else {
        await repo.update(
          _existing.copyWith(
            name: state.name.trim(),
            periodicAmount: periodic,
            cadence: state.cadence,
            targetAmount: target,
            clearTargetAmount: target == null,
            targetDate: state.targetDate,
            clearTargetDate: state.targetDate == null,
          ),
        );
      }
      _ref.invalidate(savingGoalsModelProvider);
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
      return false;
    }
  }
}