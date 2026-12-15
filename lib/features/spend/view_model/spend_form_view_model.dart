import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../di/providers.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/spend_transaction.dart';
import '../../expenses/view_model/expense_form_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';
import 'spend_list_view_model.dart';

class SpendFormArgs {
  const SpendFormArgs({
    required this.categories,
    required this.expenses,
    this.existing,
  });

  final List<BudgetCategory> categories;
  final List<Expense> expenses;
  final SpendTransaction? existing;

  @override
  bool operator ==(Object other) =>
      other is SpendFormArgs && other.existing?.id == existing?.id;

  @override
  int get hashCode => existing?.id.hashCode ?? 0;
}

class ExpenseOptionUi {
  const ExpenseOptionUi({required this.id, required this.label});

  final String id;
  final String label;
}

class SpendFormUiState {
  const SpendFormUiState({
    required this.amountText,
    required this.categoryId,
    required this.spentOn,
    required this.categoryOptions,
    required this.expenseOptions,
    required this.isEditing,
    this.expenseId,
    this.notes = '',
    this.isSaving = false,
    this.errorMessage,
  });

  final String amountText;
  final String? categoryId;
  final DateTime spentOn;
  final String? expenseId;
  final String notes;
  final List<CategoryOptionUi> categoryOptions;
  final List<ExpenseOptionUi> expenseOptions;
  final bool isEditing;
  final bool isSaving;
  final String? errorMessage;

  SpendFormUiState copyWith({
    String? amountText,
    String? categoryId,
    DateTime? spentOn,
    String? expenseId,
    bool clearExpenseId = false,
    String? notes,
    List<CategoryOptionUi>? categoryOptions,
    List<ExpenseOptionUi>? expenseOptions,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SpendFormUiState(
      amountText: amountText ?? this.amountText,
      categoryId: categoryId ?? this.categoryId,
      spentOn: spentOn ?? this.spentOn,
      expenseId: clearExpenseId ? null : (expenseId ?? this.expenseId),
      notes: notes ?? this.notes,
      categoryOptions: categoryOptions ?? this.categoryOptions,
      expenseOptions: expenseOptions ?? this.expenseOptions,
      isEditing: isEditing,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final spendFormViewModelProvider = StateNotifierProvider.autoDispose
    .family<SpendFormViewModel, SpendFormUiState, SpendFormArgs>(
  (ref, args) => SpendFormViewModel(ref, args),
);

class SpendFormViewModel extends StateNotifier<SpendFormUiState> {
  SpendFormViewModel(this._ref, SpendFormArgs args)
      : _existing = args.existing,
        _expenses = args.expenses,
        super(_initial(args));

  final Ref _ref;
  final SpendTransaction? _existing;
  final List<Expense> _expenses;

  static SpendFormUiState _initial(SpendFormArgs args) {
    final options = _categoryOptions(args.categories);
    final expenseOptions = _expenseOptions(args.expenses);
    final existing = args.existing;
    return SpendFormUiState(
      amountText: existing == null ? '' : existing.amount.toStringAsFixed(2),
      categoryId: existing?.categoryId ??
          (options.isEmpty ? null : options.first.id),
      spentOn: existing?.spentOn ?? DateTime.now(),
      expenseId: existing?.expenseId,
      notes: existing?.notes ?? '',
      categoryOptions: options,
      expenseOptions: expenseOptions,
      isEditing: existing != null,
    );
  }

  static List<CategoryOptionUi> _categoryOptions(
    List<BudgetCategory> categories,
  ) {
    final tops = categories.where((c) => c.isTopLevel).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final items = <CategoryOptionUi>[];
    for (final top in tops) {
      items.add(CategoryOptionUi(id: top.id, label: top.name));
      final subs = categories.where((c) => c.parentId == top.id).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      for (final sub in subs) {
        items.add(
          CategoryOptionUi(id: sub.id, label: '${top.name} › ${sub.name}'),
        );
      }
    }
    return items;
  }

  static List<ExpenseOptionUi> _expenseOptions(List<Expense> expenses) {
    final sorted = [...expenses]..sort((a, b) => a.name.compareTo(b.name));
    return [
      for (final e in sorted) ExpenseOptionUi(id: e.id, label: e.name),
    ];
  }

  Expense? _expenseById(String? id) {
    if (id == null) return null;
    for (final e in _expenses) {
      if (e.id == id) return e;
    }
    return null;
  }

  void setAmountText(String value) =>
      state = state.copyWith(amountText: value);

  void setCategoryId(String value) {
    final linked = _expenseById(state.expenseId);
    if (linked != null && linked.categoryId != value) {
      state = state.copyWith(categoryId: value, clearExpenseId: true);
    } else {
      state = state.copyWith(categoryId: value);
    }
  }

  void setSpentOn(DateTime value) => state = state.copyWith(spentOn: value);

  void setExpenseId(String? value) {
    if (value == null) {
      state = state.copyWith(clearExpenseId: true);
      return;
    }
    final expense = _expenseById(value);
    if (expense != null) {
      state = state.copyWith(
        expenseId: value,
        categoryId: expense.categoryId,
        amountText: state.amountText.isEmpty
            ? expense.amount.toStringAsFixed(2)
            : state.amountText,
      );
    } else {
      state = state.copyWith(expenseId: value);
    }
  }

  void setNotes(String value) => state = state.copyWith(notes: value);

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
    if (state.categoryId == null) {
      state = state.copyWith(errorMessage: l10n.createCategoriesFirst);
      return false;
    }

    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final repo = _ref.read(spendTransactionRepositoryProvider);
      if (_existing == null) {
        await repo.create(
          categoryId: state.categoryId!,
          amount: amount,
          spentOn: state.spentOn,
          expenseId: state.expenseId,
          notes: state.notes.trim().isEmpty ? null : state.notes.trim(),
        );
      } else {
        await repo.update(
          _existing.copyWith(
            categoryId: state.categoryId!,
            amount: amount,
            spentOn: state.spentOn,
            expenseId: state.expenseId,
            clearExpenseId: state.expenseId == null,
            notes: state.notes.trim().isEmpty ? null : state.notes.trim(),
            clearNotes: state.notes.trim().isEmpty,
          ),
        );
      }
      _ref.invalidate(spendTransactionsModelProvider);
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
      return false;
    }
  }
}
