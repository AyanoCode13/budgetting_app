import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../di/providers.dart';
import '../../../domain/models/cadence.dart';
import '../../../domain/models/income_source.dart';
import '../../home/view_model/home_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';

class IncomeFormArgs {
  const IncomeFormArgs({this.existing});

  final IncomeSource? existing;

  @override
  bool operator ==(Object other) =>
      other is IncomeFormArgs && other.existing?.id == existing?.id;

  @override
  int get hashCode => existing?.id.hashCode ?? 0;
}

class IncomeFormUiState {
  const IncomeFormUiState({
    required this.name,
    required this.amountText,
    required this.cadence,
    required this.isEditing,
    this.startsOn,
    this.isSaving = false,
    this.errorMessage,
  });

  final String name;
  final String amountText;
  final Cadence cadence;
  final DateTime? startsOn;
  final bool isEditing;
  final bool isSaving;
  final String? errorMessage;

  bool get showDatePicker => cadence == Cadence.oneTime;

  IncomeFormUiState copyWith({
    String? name,
    String? amountText,
    Cadence? cadence,
    DateTime? startsOn,
    bool clearStartsOn = false,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return IncomeFormUiState(
      name: name ?? this.name,
      amountText: amountText ?? this.amountText,
      cadence: cadence ?? this.cadence,
      startsOn: clearStartsOn ? null : (startsOn ?? this.startsOn),
      isEditing: isEditing,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final incomeFormViewModelProvider = StateNotifierProvider.autoDispose
    .family<IncomeFormViewModel, IncomeFormUiState, IncomeFormArgs>(
  (ref, args) => IncomeFormViewModel(ref, args.existing),
);

class IncomeFormViewModel extends StateNotifier<IncomeFormUiState> {
  IncomeFormViewModel(this._ref, this._existing)
      : super(
          IncomeFormUiState(
            name: _existing?.name ?? '',
            amountText:
                _existing == null ? '' : _existing.amount.toStringAsFixed(2),
            cadence: _existing?.cadence ?? Cadence.monthly,
            startsOn: _existing?.startsOn,
            isEditing: _existing != null,
          ),
        );

  final Ref _ref;
  final IncomeSource? _existing;

  void setName(String value) => state = state.copyWith(name: value);
  void setAmountText(String value) => state = state.copyWith(amountText: value);
  void setCadence(Cadence value) => state = state.copyWith(cadence: value);
  void setStartsOn(DateTime? value) => state = state.copyWith(
        startsOn: value,
        clearStartsOn: value == null,
      );

  String? validateName(String? value) {
    final l10n = _ref.read(appLocalizationsProvider);
    return (value == null || value.trim().isEmpty) ? l10n.required : null;
  }

  String? validateAmount(String? value) {
    final l10n = _ref.read(appLocalizationsProvider);
    final parsed = double.tryParse(value ?? '');
    if (parsed == null) return l10n.amountInvalid;
    if (parsed < 0) return l10n.amountNegative;
    return null;
  }

  Future<bool> save() async {
    final l10n = _ref.read(appLocalizationsProvider);
    final amount = double.tryParse(state.amountText);
    if (amount == null) {
      state = state.copyWith(errorMessage: l10n.amountInvalid);
      return false;
    }

    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final repo = _ref.read(incomeRepositoryProvider);
      if (_existing == null) {
        await repo.create(
          name: state.name.trim(),
          amount: amount,
          cadence: state.cadence.apiValue,
          startsOn: state.startsOn,
        );
      } else {
        await repo.update(
          _existing.copyWith(
            name: state.name.trim(),
            amount: amount,
            cadence: state.cadence,
            startsOn: state.startsOn,
            clearStartsOn: state.startsOn == null,
          ),
        );
      }
      _ref.invalidate(incomesModelProvider);
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
      return false;
    }
  }
}
