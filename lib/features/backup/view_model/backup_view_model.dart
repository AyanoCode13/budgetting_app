import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../di/providers.dart';
import '../../../domain/backup/backup_bundle.dart';
import '../../home/view_model/home_view_model.dart';
import '../../savings/view_model/saving_goal_list_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';
import '../../spend/view_model/spend_transactions_controller.dart';

class BackupUiState {
  const BackupUiState({
    this.isBusy = false,
    this.message,
    this.isError = false,
  });

  final bool isBusy;
  final String? message;
  final bool isError;

  BackupUiState copyWith({
    bool? isBusy,
    String? message,
    bool? isError,
    bool clearMessage = false,
  }) {
    return BackupUiState(
      isBusy: isBusy ?? this.isBusy,
      message: clearMessage ? null : (message ?? this.message),
      isError: clearMessage ? false : (isError ?? this.isError),
    );
  }
}

final backupViewModelProvider =
    StateNotifierProvider.autoDispose<BackupViewModel, BackupUiState>((ref) {
  return BackupViewModel(ref);
});

class BackupViewModel extends StateNotifier<BackupUiState> {
  BackupViewModel(this._ref) : super(const BackupUiState());

  final Ref _ref;

  void clearMessage() {
    state = state.copyWith(clearMessage: true);
  }

  Future<void> backup() async {
    if (state.isBusy) return;
    final l10n = _ref.read(appLocalizationsProvider);
    state = state.copyWith(isBusy: true, clearMessage: true);
    try {
      final spend = _ref.read(spendTransactionsControllerProvider).transactions;
      await _ref.read(backupServiceProvider).exportAndShare(
            spendOverride: spend,
            subject: l10n.backupShareSubject,
          );
      state = state.copyWith(
        isBusy: false,
        message: l10n.backupSuccess,
        isError: false,
      );
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        message: e.toString(),
        isError: true,
      );
    }
  }

  /// Picks a JSON file and parses it (caller confirms before [restoreBundle]).
  Future<BackupBundle?> pickBackupFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return BackupBundle.decode(utf8.decode(bytes));
  }

  Future<void> restoreBundle(BackupBundle bundle) async {
    if (state.isBusy) return;
    final l10n = _ref.read(appLocalizationsProvider);
    state = state.copyWith(isBusy: true, clearMessage: true);
    try {
      await _ref.read(backupServiceProvider).restore(bundle);
      await _ref.read(entityListCacheProvider).clearAll();
      _ref.read(settingsViewModelProvider.notifier).reloadFromRepository();
      _ref.invalidate(incomesModelProvider);
      _ref.invalidate(categoriesModelProvider);
      _ref.invalidate(incomeCategoriesModelProvider);
      _ref.invalidate(expensesModelProvider);
      _ref.invalidate(savingGoalsModelProvider);
      _ref.invalidate(savingContributionsModelProvider);
      await _ref.read(spendTransactionsControllerProvider.notifier).refresh();
      state = state.copyWith(
        isBusy: false,
        message: l10n.restoreSuccess,
        isError: false,
      );
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        message: e.toString(),
        isError: true,
      );
    }
  }
}
