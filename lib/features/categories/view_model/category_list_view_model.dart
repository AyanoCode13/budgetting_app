import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../di/providers.dart';
import '../../../domain/models/category.dart';
import '../../home/view_model/home_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';

class CategoryChildUi {
  const CategoryChildUi({required this.id, required this.name, this.iconKey});

  final String id;
  final String name;
  final String? iconKey;
}

class CategoryNodeUi {
  const CategoryNodeUi({
    required this.id,
    required this.name,
    required this.children,
    this.monthlyBudget,
    this.iconKey,
  });

  final String id;
  final String name;
  final List<CategoryChildUi> children;
  final double? monthlyBudget;
  final String? iconKey;
}

class CategoryListUiState {
  const CategoryListUiState({
    required this.nodes,
    this.errorMessage,
    this.undoMessage,
  });

  final AsyncValue<List<CategoryNodeUi>> nodes;
  final String? errorMessage;
  final String? undoMessage;
}

/// Snapshot used to restore after delete.
class PendingCategoryDeletion {
  const PendingCategoryDeletion({required this.rows, required this.label});

  /// Parents first, then children.
  final List<BudgetCategory> rows;
  final String label;
}

final categoryListViewModelProvider =
    StateNotifierProvider<CategoryListViewModel, CategoryListUiState>((ref) {
      return CategoryListViewModel(ref);
    });

class CategoryListViewModel extends StateNotifier<CategoryListUiState> {
  CategoryListViewModel(this._ref)
    : super(const CategoryListUiState(nodes: AsyncValue.loading())) {
    _ref.listen(categoriesModelProvider, (previous, next) => _rebuild());
    _rebuild();
  }

  final Ref _ref;
  PendingCategoryDeletion? _pendingDeletion;

  Future<void> refresh() async {
    _ref.invalidate(categoriesModelProvider);
  }

  Future<BudgetCategory?> add({
    required String name,
    String? parentId,
    String? iconKey,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    try {
      final created = await _ref
          .read(categoryRepositoryProvider)
          .create(name: trimmed, parentId: parentId, iconKey: iconKey);
      _ref.invalidate(categoriesModelProvider);
      return created;
    } catch (e) {
      state = CategoryListUiState(
        nodes: state.nodes,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  Future<void> setMonthlyBudget({
    required String id,
    required double? monthlyBudget,
  }) async {
    try {
      await _ref
          .read(categoryRepositoryProvider)
          .setMonthlyBudget(id: id, monthlyBudget: monthlyBudget);
      _ref.invalidate(categoriesModelProvider);
    } catch (e) {
      state = CategoryListUiState(
        nodes: state.nodes,
        errorMessage: e.toString(),
      );
    }
  }

  /// Deletes immediately; call [undoDelete] from the snackbar action.
  Future<bool> delete(String id) async {
    final l10n = _ref.read(appLocalizationsProvider);
    final categories =
        _ref.read(categoriesModelProvider).valueOrNull ?? const [];
    BudgetCategory? target;
    for (final c in categories) {
      if (c.id == id) {
        target = c;
        break;
      }
    }
    if (target == null) return false;

    final children = categories.where((c) => c.parentId == id).toList();
    final rows = target.isTopLevel ? [target, ...children] : [target];

    try {
      await _ref.read(categoryRepositoryProvider).delete(id);
      _pendingDeletion = PendingCategoryDeletion(
        rows: rows,
        label: target.name,
      );
      _ref.invalidate(categoriesModelProvider);
      state = CategoryListUiState(
        nodes: state.nodes,
        undoMessage: l10n.categoryDeleted(target.name),
      );
      return true;
    } catch (e) {
      _pendingDeletion = null;
      state = CategoryListUiState(
        nodes: state.nodes,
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
      final repo = _ref.read(categoryRepositoryProvider);
      for (final row in pending.rows) {
        if (row.parentId == null) {
          await repo.restore(row);
        }
      }
      for (final row in pending.rows) {
        if (row.parentId != null) {
          await repo.restore(row);
        }
      }
      _ref.invalidate(categoriesModelProvider);
    } catch (e) {
      state = CategoryListUiState(
        nodes: state.nodes,
        errorMessage: e.toString(),
      );
    }
  }

  void clearPendingDeletion() {
    _pendingDeletion = null;
  }

  void clearError() {
    state = CategoryListUiState(nodes: state.nodes);
  }

  void clearUndoMessage() {
    state = CategoryListUiState(nodes: state.nodes);
  }

  void _rebuild() {
    final async = _ref.read(categoriesModelProvider);
    state = CategoryListUiState(
      nodes: async.whenData(_toTree),
      errorMessage: state.errorMessage,
      undoMessage: state.undoMessage,
    );
  }

  static List<CategoryNodeUi> _toTree(List<BudgetCategory> categories) {
    final tops = categories.where((c) => c.isTopLevel).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return tops.map((top) {
      final children = categories.where((c) => c.parentId == top.id).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return CategoryNodeUi(
        id: top.id,
        name: top.name,
        monthlyBudget: top.monthlyBudget,
        iconKey: top.iconKey,
        children: children
            .map(
              (c) =>
                  CategoryChildUi(id: c.id, name: c.name, iconKey: c.iconKey),
            )
            .toList(),
      );
    }).toList();
  }
}
