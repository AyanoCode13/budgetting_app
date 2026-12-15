import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../di/providers.dart';
import '../../../domain/models/income_category.dart';
import '../../home/view_model/home_view_model.dart';

class IncomeCategoryListUiState {
  const IncomeCategoryListUiState({
    required this.items,
    this.errorMessage,
  });

  final AsyncValue<List<IncomeCategory>> items;
  final String? errorMessage;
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

  Future<void> delete(String id) async {
    try {
      await _ref.read(incomeCategoryRepositoryProvider).delete(id);
      _ref.invalidate(incomeCategoriesModelProvider);
    } catch (e) {
      state = IncomeCategoryListUiState(
        items: state.items,
        errorMessage: 'Could not delete (in use?): $e',
      );
    }
  }

  void clearError() {
    state = IncomeCategoryListUiState(items: state.items);
  }

  void _rebuild() {
    state = IncomeCategoryListUiState(
      items: _ref.read(incomeCategoriesModelProvider),
    );
  }
}
