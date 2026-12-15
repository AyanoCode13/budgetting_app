import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../di/providers.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/spend_transaction.dart';
import '../../expenses/view_model/expense_form_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';
import 'spend_transactions_controller.dart';

class SpendFormArgs {
  const SpendFormArgs({
    required this.categories,
    required this.expenses,
    this.existing,
    this.prefillExpense,
  });

  final List<BudgetCategory> categories;
  final List<Expense> expenses;
  final SpendTransaction? existing;

  /// When creating a new log, optionally link/prefill from a planned expense.
  final Expense? prefillExpense;

  @override
  bool operator ==(Object other) =>
      other is SpendFormArgs &&
      other.existing?.id == existing?.id &&
      other.prefillExpense?.id == prefillExpense?.id;

  @override
  int get hashCode => Object.hash(existing?.id, prefillExpense?.id);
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
    this.receiptPath,
    this.receiptAbsolutePath,
    this.isScanning = false,
    this.isSaving = false,
    this.errorMessage,
    this.infoMessage,
  });

  final String amountText;
  final String? categoryId;
  final DateTime spentOn;
  final String? expenseId;
  final String notes;
  final String? receiptPath;
  final String? receiptAbsolutePath;
  final List<CategoryOptionUi> categoryOptions;
  final List<ExpenseOptionUi> expenseOptions;
  final bool isEditing;
  final bool isScanning;
  final bool isSaving;
  final String? errorMessage;
  final String? infoMessage;

  bool get hasReceipt =>
      receiptPath != null && receiptPath!.trim().isNotEmpty;

  SpendFormUiState copyWith({
    String? amountText,
    String? categoryId,
    DateTime? spentOn,
    String? expenseId,
    bool clearExpenseId = false,
    String? notes,
    String? receiptPath,
    bool clearReceiptPath = false,
    String? receiptAbsolutePath,
    bool clearReceiptAbsolutePath = false,
    List<CategoryOptionUi>? categoryOptions,
    List<ExpenseOptionUi>? expenseOptions,
    bool? isScanning,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
    String? infoMessage,
    bool clearInfo = false,
  }) {
    return SpendFormUiState(
      amountText: amountText ?? this.amountText,
      categoryId: categoryId ?? this.categoryId,
      spentOn: spentOn ?? this.spentOn,
      expenseId: clearExpenseId ? null : (expenseId ?? this.expenseId),
      notes: notes ?? this.notes,
      receiptPath:
          clearReceiptPath ? null : (receiptPath ?? this.receiptPath),
      receiptAbsolutePath: clearReceiptAbsolutePath
          ? null
          : (receiptAbsolutePath ?? this.receiptAbsolutePath),
      categoryOptions: categoryOptions ?? this.categoryOptions,
      expenseOptions: expenseOptions ?? this.expenseOptions,
      isEditing: isEditing,
      isScanning: isScanning ?? this.isScanning,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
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
        _initialReceiptPath = args.existing?.receiptPath,
        super(_initial(args)) {
    _resolveReceiptPreview();
  }

  final Ref _ref;
  final SpendTransaction? _existing;
  final List<Expense> _expenses;
  final String? _initialReceiptPath;
  bool _committed = false;

  @override
  void dispose() {
    if (!_committed) {
      final path = state.receiptPath;
      if (path != null && path != _initialReceiptPath) {
        unawaited(_ref.read(receiptStoreProvider).delete(path));
      }
    }
    super.dispose();
  }

  static SpendFormUiState _initial(SpendFormArgs args) {
    final options = _categoryOptions(args.categories);
    final expenseOptions = _expenseOptions(args.expenses);
    final existing = args.existing;
    final prefill = args.prefillExpense;

    if (existing != null) {
      return SpendFormUiState(
        amountText: existing.amount.toStringAsFixed(2),
        categoryId: existing.categoryId,
        spentOn: existing.spentOn,
        expenseId: existing.expenseId,
        notes: existing.notes ?? '',
        receiptPath: existing.receiptPath,
        categoryOptions: options,
        expenseOptions: expenseOptions,
        isEditing: true,
      );
    }

    if (prefill != null) {
      return SpendFormUiState(
        amountText: prefill.amount.toStringAsFixed(2),
        categoryId: prefill.categoryId,
        spentOn: DateTime.now(),
        expenseId: prefill.id,
        notes: '',
        categoryOptions: options,
        expenseOptions: expenseOptions,
        isEditing: false,
      );
    }

    return SpendFormUiState(
      amountText: '',
      categoryId: options.isEmpty ? null : options.first.id,
      spentOn: DateTime.now(),
      categoryOptions: options,
      expenseOptions: expenseOptions,
      isEditing: false,
    );
  }

  Future<void> _resolveReceiptPreview() async {
    final relative = state.receiptPath;
    if (relative == null || relative.isEmpty) return;
    final file = await _ref.read(receiptStoreProvider).fileFor(relative);
    if (!mounted) return;
    if (file != null) {
      state = state.copyWith(receiptAbsolutePath: file.path);
    }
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

  void clearInfo() => state = state.copyWith(clearInfo: true);

  String? validateAmount(String? value) {
    final l10n = _ref.read(appLocalizationsProvider);
    final parsed = double.tryParse(value ?? '');
    if (parsed == null) return l10n.amountInvalid;
    if (parsed < 0) return l10n.amountNegative;
    return null;
  }

  Future<void> scanReceipt(ImageSource source) async {
    final l10n = _ref.read(appLocalizationsProvider);
    state = state.copyWith(isScanning: true, clearError: true, clearInfo: true);
    try {
      final scan = await _ref.read(receiptScannerProvider).pickAndScan(
            source: source,
          );
      if (scan == null) {
        state = state.copyWith(isScanning: false);
        return;
      }

      final store = _ref.read(receiptStoreProvider);
      final previous = state.receiptPath;
      final relative = await store.importFromPath(scan.sourcePath);
      // Drop a newly imported file if we replace another new one this session.
      if (previous != null &&
          previous.isNotEmpty &&
          previous != _initialReceiptPath) {
        await store.delete(previous);
      }

      final abs = await store.absolutePath(relative);
      final amountText = scan.amount != null
          ? scan.amount!.toStringAsFixed(2)
          : state.amountText;

      state = state.copyWith(
        isScanning: false,
        receiptPath: relative,
        receiptAbsolutePath: abs,
        amountText: amountText,
        infoMessage: scan.amount != null
            ? l10n.receiptAmountDetected(amountText)
            : l10n.receiptAmountNotFound,
      );
    } catch (e) {
      state = state.copyWith(
        isScanning: false,
        errorMessage: l10n.receiptScanFailed(e.toString()),
      );
    }
  }

  Future<void> removeReceipt() async {
    final current = state.receiptPath;
    if (current == null) return;
    // Only delete immediately if this file was added in this edit session.
    if (current != _initialReceiptPath) {
      await _ref.read(receiptStoreProvider).delete(current);
    }
    state = state.copyWith(
      clearReceiptPath: true,
      clearReceiptAbsolutePath: true,
      clearInfo: true,
    );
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
      final controller =
          _ref.read(spendTransactionsControllerProvider.notifier);
      final receiptPath = state.receiptPath;
      if (_existing == null) {
        await controller.logSpend(
          categoryId: state.categoryId!,
          amount: amount,
          spentOn: state.spentOn,
          expenseId: state.expenseId,
          notes: state.notes.trim().isEmpty ? null : state.notes.trim(),
          receiptPath: receiptPath,
        );
      } else {
        final clearReceipt = receiptPath == null || receiptPath.isEmpty;
        await controller.update(
          _existing.copyWith(
            categoryId: state.categoryId!,
            amount: amount,
            spentOn: state.spentOn,
            expenseId: state.expenseId,
            clearExpenseId: state.expenseId == null,
            notes: state.notes.trim().isEmpty ? null : state.notes.trim(),
            clearNotes: state.notes.trim().isEmpty,
            receiptPath: clearReceipt ? null : receiptPath,
            clearReceiptPath: clearReceipt,
          ),
          previousReceiptPath: clearReceipt || receiptPath != _initialReceiptPath
              ? _initialReceiptPath
              : null,
        );
      }
      _committed = true;
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
      return false;
    }
  }
}
