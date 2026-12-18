import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../di/providers.dart';
import '../../../domain/models/cadence.dart';
import '../../../domain/models/income_category.dart';
import '../../../domain/models/income_source.dart';
import '../../home/view_model/home_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';

class IncomeFormArgs {
  const IncomeFormArgs({
    required this.categories,
    this.existing,
  });

  final List<IncomeCategory> categories;
  final IncomeSource? existing;

  @override
  bool operator ==(Object other) =>
      other is IncomeFormArgs &&
      other.existing?.id == existing?.id &&
      other.categories.length == categories.length;

  @override
  int get hashCode => Object.hash(existing?.id, categories.length);
}

class IncomeFormUiState {
  const IncomeFormUiState({
    required this.name,
    required this.amountText,
    required this.cadence,
    required this.categoryId,
    required this.categories,
    required this.isEditing,
    this.startsOn,
    this.isSaving = false,
    this.errorMessage,
  });

  final String name;
  final String amountText;
  final Cadence cadence;
  final String categoryId;
  final List<IncomeCategory> categories;
  final DateTime? startsOn;
  final bool isEditing;
  final bool isSaving;
  final String? errorMessage;

  bool get showDatePicker => cadence == Cadence.oneTime;

  IncomeFormUiState copyWith({
    String? name,
    String? amountText,
    Cadence? cadence,
    String? categoryId,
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
      categoryId: categoryId ?? this.categoryId,
      categories: categories,
      startsOn: clearStartsOn ? null : (startsOn ?? this.startsOn),
      isEditing: isEditing,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final incomeFormViewModelProvider = StateNotifierProvider.autoDispose
    .family<IncomeFormViewModel, IncomeFormUiState, IncomeFormArgs>(
  (ref, args) => IncomeFormViewModel(ref, args),
);

class IncomeFormViewModel extends StateNotifier<IncomeFormUiState> {
  IncomeFormViewModel(this._ref, IncomeFormArgs args)
      : _existing = args.existing,
        super(_initial(args));

  final Ref _ref;
  final IncomeSource? _existing;

  static IncomeFormUiState _initial(IncomeFormArgs args) {
    final existing = args.existing;
    final categories = args.categories;
    final fallbackId = categories.isNotEmpty ? categories.first.id : '';
    final categoryId = existing?.categoryId ?? fallbackId;
    final categoryName = _categoryName(categories, categoryId);
    return IncomeFormUiState(
      name: existing?.name ?? categoryName,
      amountText:
          existing == null ? '' : existing.amount.toStringAsFixed(2),
      cadence: existing?.cadence ?? Cadence.monthly,
      categoryId: categoryId,
      categories: categories,
      startsOn: existing?.startsOn,
      isEditing: existing != null,
    );
  }

  static String _categoryName(List<IncomeCategory> categories, String id) {
    for (final c in categories) {
      if (c.id == id) return c.name;
    }
    return categories.isNotEmpty ? categories.first.name : '';
  }

  void setName(String value) => state = state.copyWith(name: value);
  void setAmountText(String value) => state = state.copyWith(amountText: value);
  void setCadence(Cadence value) => state = state.copyWith(cadence: value);
  void setCategoryId(String value) {
    state = state.copyWith(
      categoryId: value,
      name: _categoryName(state.categories, value),
    );
  }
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
    if (state.categoryId.isEmpty) {
      state = state.copyWith(errorMessage: l10n.createIncomeCategoriesFirst);
      return false;
    }

    final name = state.name.trim().isEmpty
        ? _categoryName(state.categories, state.categoryId)
        : state.name.trim();

    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final repo = _ref.read(incomeRepositoryProvider);
      if (_existing == null) {
        await repo.create(
          name: name,
          amount: amount,
          cadence: state.cadence.apiValue,
          categoryId: state.categoryId,
          startsOn: state.startsOn,
        );
      } else {
        await repo.update(
          _existing.copyWith(
            name: name,
            amount: amount,
            cadence: state.cadence,
            categoryId: state.categoryId,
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
