import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../di/providers.dart';
import '../../../domain/models/category.dart';
import '../../home/view_model/home_view_model.dart';

class CategoryChildUi {
  const CategoryChildUi({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

class CategoryNodeUi {
  const CategoryNodeUi({
    required this.id,
    required this.name,
    required this.children,
    this.monthlyBudget,
  });

  final String id;
  final String name;
  final List<CategoryChildUi> children;
  final double? monthlyBudget;
}

class CategoryListUiState {
  const CategoryListUiState({
    required this.nodes,
    this.errorMessage,
  });

  final AsyncValue<List<CategoryNodeUi>> nodes;
  final String? errorMessage;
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

  Future<void> refresh() async {
    _ref.invalidate(categoriesModelProvider);
  }

  Future<void> add({
    required String name,
    String? parentId,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    try {
      await _ref.read(categoryRepositoryProvider).create(
            name: trimmed,
            parentId: parentId,
          );
      _ref.invalidate(categoriesModelProvider);
    } catch (e) {
      state = CategoryListUiState(
        nodes: state.nodes,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> setMonthlyBudget({
    required String id,
    required double? monthlyBudget,
  }) async {
    try {
      await _ref.read(categoryRepositoryProvider).setMonthlyBudget(
            id: id,
            monthlyBudget: monthlyBudget,
          );
      _ref.invalidate(categoriesModelProvider);
    } catch (e) {
      state = CategoryListUiState(
        nodes: state.nodes,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> delete(String id) async {
    try {
      await _ref.read(categoryRepositoryProvider).delete(id);
      _ref.invalidate(categoriesModelProvider);
    } catch (e) {
      state = CategoryListUiState(
        nodes: state.nodes,
        errorMessage: 'Could not delete (in use?): $e',
      );
    }
  }

  void clearError() {
    state = CategoryListUiState(nodes: state.nodes);
  }

  void _rebuild() {
    final async = _ref.read(categoriesModelProvider);
    state = CategoryListUiState(
      nodes: async.whenData(_toTree),
    );
  }

  static List<CategoryNodeUi> _toTree(List<BudgetCategory> categories) {
    final tops = categories.where((c) => c.isTopLevel).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return tops.map((top) {
      final children = categories
          .where((c) => c.parentId == top.id)
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return CategoryNodeUi(
        id: top.id,
        name: top.name,
        monthlyBudget: top.monthlyBudget,
        children: children
            .map((c) => CategoryChildUi(id: c.id, name: c.name))
            .toList(),
      );
    }).toList();
  }
}
