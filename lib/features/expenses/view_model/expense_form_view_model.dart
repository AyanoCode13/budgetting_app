import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/notifications/reminder_scheduler.dart';
import '../../../di/providers.dart';
import '../../../domain/budget_math.dart';
import '../../../domain/models/cadence.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/expense.dart';
import '../../home/view_model/home_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';

class CategoryOptionUi {
  const CategoryOptionUi({required this.id, required this.label, this.iconKey});

  final String id;
  final String label;
  final String? iconKey;
}

class ExpenseFormArgs {
  const ExpenseFormArgs({required this.categories, this.existing});

  final List<BudgetCategory> categories;
  final Expense? existing;

  @override
  bool operator ==(Object other) =>
      other is ExpenseFormArgs && other.existing?.id == existing?.id;

  @override
  int get hashCode => existing?.id.hashCode ?? 0;
}

const notifyLeadOptions = [0, 1, 3, 7, 14];

class ExpenseFormUiState {
  const ExpenseFormUiState({
    required this.name,
    required this.amountText,
    required this.notes,
    required this.cadence,
    required this.categoryId,
    required this.categoryOptions,
    required this.isEditing,
    required this.goalAmountText,
    this.showGoalField = false,
    this.occursOn,
    this.timeSensitive = false,
    this.notifyDaysBefore = 3,
    this.dueDay = 1,
    this.isSaving = false,
    this.errorMessage,
  });

  final String name;
  final String amountText;
  final String notes;
  final Cadence cadence;
  final String categoryId;
  final List<CategoryOptionUi> categoryOptions;
  final String goalAmountText;
  final bool showGoalField;
  final DateTime? occursOn;
  final bool timeSensitive;
  final int notifyDaysBefore;
  final int dueDay;
  final bool isEditing;
  final bool isSaving;
  final String? errorMessage;

  bool get showDatePicker => cadence == Cadence.oneTime;

  bool get showDueDay =>
      timeSensitive &&
      cadence != Cadence.oneTime &&
      cadence != Cadence.weekly &&
      cadence != Cadence.biweekly;

  bool get showWeeklyAnchor =>
      timeSensitive &&
      (cadence == Cadence.weekly || cadence == Cadence.biweekly);

  ExpenseFormUiState copyWith({
    String? name,
    String? amountText,
    String? notes,
    Cadence? cadence,
    String? categoryId,
    List<CategoryOptionUi>? categoryOptions,
    String? goalAmountText,
    bool? showGoalField,
    DateTime? occursOn,
    bool clearOccursOn = false,
    bool? timeSensitive,
    int? notifyDaysBefore,
    int? dueDay,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ExpenseFormUiState(
      name: name ?? this.name,
      amountText: amountText ?? this.amountText,
      notes: notes ?? this.notes,
      cadence: cadence ?? this.cadence,
      categoryId: categoryId ?? this.categoryId,
      categoryOptions: categoryOptions ?? this.categoryOptions,
      goalAmountText: goalAmountText ?? this.goalAmountText,
      showGoalField: showGoalField ?? this.showGoalField,
      occursOn: clearOccursOn ? null : (occursOn ?? this.occursOn),
      timeSensitive: timeSensitive ?? this.timeSensitive,
      notifyDaysBefore: notifyDaysBefore ?? this.notifyDaysBefore,
      dueDay: dueDay ?? this.dueDay,
      isEditing: isEditing,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final expenseFormViewModelProvider = StateNotifierProvider.autoDispose
    .family<ExpenseFormViewModel, ExpenseFormUiState, ExpenseFormArgs>(
      (ref, args) => ExpenseFormViewModel(ref, args),
    );

class ExpenseFormViewModel extends StateNotifier<ExpenseFormUiState> {
  ExpenseFormViewModel(this._ref, ExpenseFormArgs args)
    : _existing = args.existing,
      super(_initial(args)) {
    _ref.listen(categoriesModelProvider, (previous, next) {
      final categories = next.valueOrNull;
      if (categories == null) return;
      _applyCategories(categories);
    });
  }

  final Ref _ref;
  final Expense? _existing;

  List<BudgetCategory> get _categories =>
      _ref.read(categoriesModelProvider).valueOrNull ?? const [];

  void _applyCategories(List<BudgetCategory> categories) {
    final options = _options(categories);
    var categoryId = state.categoryId;
    if (categoryId.isEmpty) {
      categoryId = options.isNotEmpty ? options.first.id : '';
    }
    state = state.copyWith(
      categoryOptions: options,
      categoryId: categoryId,
      showGoalField: _showGoalField(categories, categoryId),
    );
  }

  static ExpenseFormUiState _initial(ExpenseFormArgs args) {
    final options = _options(args.categories);
    final existing = args.existing;
    final categoryId =
        existing?.categoryId ?? (options.isNotEmpty ? options.first.id : '');
    return ExpenseFormUiState(
      name: existing?.name ?? '',
      amountText: existing == null ? '' : existing.amount.toStringAsFixed(2),
      notes: existing?.notes ?? '',
      cadence: existing?.cadence ?? Cadence.monthly,
      categoryId: categoryId,
      categoryOptions: options,
      goalAmountText: existing?.goalAmount == null
          ? ''
          : existing!.goalAmount!.toStringAsFixed(2),
      showGoalField: _showGoalField(args.categories, categoryId),
      occursOn: existing?.occursOn,
      timeSensitive: existing?.timeSensitive ?? false,
      notifyDaysBefore: existing?.notifyDaysBefore ?? 3,
      dueDay: existing?.dueDay ?? DateTime.now().day.clamp(1, 28),
      isEditing: existing != null,
    );
  }

  static String _categoryName(List<BudgetCategory> categories, String id) {
    for (final c in categories) {
      if (c.id == id) return c.name;
    }
    return categories.isNotEmpty ? categories.first.name : '';
  }

  static List<CategoryOptionUi> _options(List<BudgetCategory> categories) {
    final tops = categories.where((c) => c.isTopLevel).toList();
    final items = <CategoryOptionUi>[];
    for (final top in tops) {
      items.add(
        CategoryOptionUi(id: top.id, label: top.name, iconKey: top.iconKey),
      );
      for (final child in categories.where((c) => c.parentId == top.id)) {
        items.add(
          CategoryOptionUi(
            id: child.id,
            label: '${top.name} → ${child.name}',
            iconKey: child.iconKey,
          ),
        );
      }
    }
    return items;
  }

  static bool _showGoalField(
    List<BudgetCategory> categories,
    String categoryId,
  ) {
    final byId = {for (final c in categories) c.id: c};
    final category = byId[categoryId];
    return category != null && categoryIsSavings(category, byId);
  }

  void setName(String value) => state = state.copyWith(name: value);
  void setAmountText(String value) => state = state.copyWith(amountText: value);
  void setNotes(String value) => state = state.copyWith(notes: value);
  void setCadence(Cadence value) => state = state.copyWith(cadence: value);
  void setCategoryId(String value) {
    state = state.copyWith(
      categoryId: value,
      showGoalField: _showGoalField(_categories, value),
    );
  }

  void setGoalAmountText(String value) =>
      state = state.copyWith(goalAmountText: value);

  String? validateGoalAmount(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final l10n = _ref.read(appLocalizationsProvider);
    final parsed = double.tryParse(value);
    if (parsed == null) return l10n.amountInvalid;
    if (parsed <= 0) return l10n.amountInvalid;
    return null;
  }

  void setOccursOn(DateTime? value) =>
      state = state.copyWith(occursOn: value, clearOccursOn: value == null);
  void setTimeSensitive(bool value) =>
      state = state.copyWith(timeSensitive: value);
  void setNotifyDaysBefore(int value) =>
      state = state.copyWith(notifyDaysBefore: value);
  void setDueDay(int value) => state = state.copyWith(dueDay: value);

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
      state = state.copyWith(errorMessage: l10n.required);
      return false;
    }
    if (state.cadence == Cadence.oneTime && state.occursOn == null) {
      state = state.copyWith(errorMessage: l10n.oneTimeNeedsDate);
      return false;
    }
    if (state.timeSensitive &&
        (state.cadence == Cadence.weekly ||
            state.cadence == Cadence.biweekly) &&
        state.occursOn == null) {
      state = state.copyWith(errorMessage: l10n.reminderNeedsAnchorDate);
      return false;
    }

    state = state.copyWith(isSaving: true, clearError: true);
    try {
      if (state.timeSensitive) {
        await _ref.read(reminderSchedulerProvider).requestPermission();
      }

      final repo = _ref.read(expenseRepositoryProvider);
      final notifyDays = state.timeSensitive ? state.notifyDaysBefore : null;
      final dueDay =
          state.timeSensitive &&
              state.cadence != Cadence.oneTime &&
              state.cadence != Cadence.weekly &&
              state.cadence != Cadence.biweekly
          ? state.dueDay
          : null;

      final name = state.name.trim().isEmpty
          ? _categoryName(_categories, state.categoryId)
          : state.name.trim();

      final goalRaw = state.showGoalField ? state.goalAmountText.trim() : '';
      final double? goalAmount = goalRaw.isEmpty
          ? null
          : double.tryParse(goalRaw);
      if (goalRaw.isNotEmpty && (goalAmount == null || goalAmount <= 0)) {
        state = state.copyWith(
          isSaving: false,
          errorMessage: l10n.amountInvalid,
        );
        return false;
      }

      if (_existing == null) {
        await repo.create(
          categoryId: state.categoryId,
          name: name,
          amount: amount,
          cadence: state.cadence.apiValue,
          occursOn: state.occursOn,
          notes: state.notes.trim(),
          timeSensitive: state.timeSensitive,
          notifyDaysBefore: notifyDays,
          dueDay: dueDay,
          goalAmount: goalAmount,
        );
      } else {
        await repo.update(
          _existing.copyWith(
            categoryId: state.categoryId,
            name: name,
            amount: amount,
            cadence: state.cadence,
            occursOn: state.occursOn,
            notes: state.notes.trim(),
            clearOccursOn: state.occursOn == null,
            timeSensitive: state.timeSensitive,
            notifyDaysBefore: notifyDays,
            dueDay: dueDay,
            clearNotifyDaysBefore: !state.timeSensitive,
            clearDueDay: dueDay == null,
            goalAmount: goalAmount,
            clearGoalAmount: goalAmount == null,
          ),
        );
      }
      _ref.invalidate(expensesModelProvider);
      await _ref.read(reminderSchedulerProvider).rescheduleAll();
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
      return false;
    }
  }
}
