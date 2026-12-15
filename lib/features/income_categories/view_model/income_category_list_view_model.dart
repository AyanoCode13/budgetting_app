import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../di/providers.dart';
import '../../../domain/models/income_category.dart';
import '../../home/view_model/home_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';

class IncomeCategoryListUiState {
  const IncomeCategoryListUiState({
    required this.items,
    this.errorMessage,
    this.undoMessage,
  });

  final AsyncValue<List<IncomeCategory>> items;
  final String? errorMessage;
  final String? undoMessage;
}

final incomeCategoryListViewModelProvider = StateNotifierProvider<
    IncomeCategoryListViewModel, IncomeCategoryListUiState>((ref) {
  return IncomeCategoryListViewModel(ref);
});

class IncomeCategoryListViewModel
    extends StateNotifier<IncomeCategoryListUiState> {
  IncomeCategoryListViewModel(this._ref)
      : super(const IncomeCategoryListUiState(items: AsyncValue.loading())) {
    _ref.listen(incomeCategoriesModelProvider, (previous, next) => _rebuild());
    _rebuild();
  }

  final Ref _ref;
  IncomeCategory? _pendingDeletion;

  Future<void> refresh() async {
    _ref.invalidate(incomeCategoriesModelProvider);
  }

  Future<void> add(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    try {
      await _ref.read(incomeCategoryRepositoryProvider).create(name: trimmed);
      _ref.invalidate(incomeCategoriesModelProvider);
    } catch (e) {
      state = IncomeCategoryListUiState(
        items: state.items,
        errorMessage: e.toString(),
      );
    }
  }

  /// Deletes immediately; call [undoDelete] from the snackbar action.
  Future<bool> delete(String id) async {
    final l10n = _ref.read(appLocalizationsProvider);
    final items =
        _ref.read(incomeCategoriesModelProvider).valueOrNull ?? const [];
    IncomeCategory? target;
    for (final c in items) {
      if (c.id == id) {
        target = c;
        break;
      }
    }
    if (target == null) return false;

    try {
      await _ref.read(incomeCategoryRepositoryProvider).delete(id);
      _pendingDeletion = target;
      _ref.invalidate(incomeCategoriesModelProvider);
      state = IncomeCategoryListUiState(
        items: state.items,
        undoMessage: l10n.categoryDeleted(target.name),
      );
      return true;
    } catch (e) {
      _pendingDeletion = null;
      state = IncomeCategoryListUiState(
        items: state.items,
        errorMessage: l10n.couldNotDeleteCategory(e.toString()),
      );
      return false;
    }
  }

  Future<void> undoDelete() async {
    final pending = _pendingDeletion;
    if (pending == null) return;
    _pendingDeletion = null;
    try {
      await _ref.read(incomeCategoryRepositoryProvider).restore(pending);
      _ref.invalidate(incomeCategoriesModelProvider);
    } catch (e) {
      state = IncomeCategoryListUiState(
        items: state.items,
        errorMessage: e.toString(),
      );
    }
  }

  void clearPendingDeletion() {
    _pendingDeletion = null;
  }

  void clearError() {
    state = IncomeCategoryListUiState(items: state.items);
  }

  void clearUndoMessage() {
    state = IncomeCategoryListUiState(items: state.items);
  }

  void _rebuild() {
    state = IncomeCategoryListUiState(
      items: _ref.read(incomeCategoriesModelProvider),
      errorMessage: state.errorMessage,
      undoMessage: state.undoMessage,
    );
  }
}
