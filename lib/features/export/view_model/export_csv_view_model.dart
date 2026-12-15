import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../data/export/csv_file_exporter.dart';
import '../../../domain/csv_export.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/expense.dart';
import '../../home/view_model/home_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';
import '../../spend/view_model/spend_transactions_controller.dart';

class ExportCsvUiState {
  const ExportCsvUiState({
    required this.kind,
    required this.period,
    this.isExporting = false,
    this.errorMessage,
  });

  final ExportPeriodKind kind;
  final DateTime period;
  final bool isExporting;
  final String? errorMessage;

  ExportCsvUiState copyWith({
    ExportPeriodKind? kind,
    DateTime? period,
    bool? isExporting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ExportCsvUiState(
      kind: kind ?? this.kind,
      period: period ?? this.period,
      isExporting: isExporting ?? this.isExporting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final exportCsvViewModelProvider =
    StateNotifierProvider.autoDispose<ExportCsvViewModel, ExportCsvUiState>(
  (ref) => ExportCsvViewModel(ref),
);

class ExportCsvViewModel extends StateNotifier<ExportCsvUiState> {
  ExportCsvViewModel(this._ref)
      : super(
          ExportCsvUiState(
            kind: ExportPeriodKind.month,
            period: _currentMonth(),
          ),
        );

  final Ref _ref;
  final _exporter = CsvFileExporter();

  static DateTime _currentMonth() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  String periodLabel() {
    final locale = _ref.read(settingsViewModelProvider).localeName;
    if (state.kind == ExportPeriodKind.month) {
      return DateFormat.yMMMM(locale).format(state.period);
    }
    return DateFormat.y(locale).format(state.period);
  }

  void setKind(ExportPeriodKind kind) {
    final period = kind == ExportPeriodKind.month
        ? DateTime(state.period.year, state.period.month)
        : DateTime(state.period.year);
    state = state.copyWith(kind: kind, period: period, clearError: true);
  }

  void previousPeriod() {
    if (state.kind == ExportPeriodKind.month) {
      state = state.copyWith(
        period: DateTime(state.period.year, state.period.month - 1),
        clearError: true,
      );
    } else {
      state = state.copyWith(
        period: DateTime(state.period.year - 1),
        clearError: true,
      );
    }
  }

  void nextPeriod() {
    if (state.kind == ExportPeriodKind.month) {
      state = state.copyWith(
        period: DateTime(state.period.year, state.period.month + 1),
        clearError: true,
      );
    } else {
      state = state.copyWith(
        period: DateTime(state.period.year + 1),
        clearError: true,
      );
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<bool> export() async {
    final l10n = _ref.read(appLocalizationsProvider);
    state = state.copyWith(isExporting: true, clearError: true);

    try {
      final spendAsync =
          _ref.read(spendTransactionsControllerProvider).asAsync;
      final categoriesAsync = _ref.read(categoriesModelProvider);
      final expensesAsync = _ref.read(expensesModelProvider);

      if (spendAsync.isLoading ||
          categoriesAsync.isLoading ||
          expensesAsync.isLoading) {
        state = state.copyWith(
          isExporting: false,
          errorMessage: l10n.exportStillLoading,
        );
        return false;
      }
      if (spendAsync.hasError) {
        state = state.copyWith(
          isExporting: false,
          errorMessage: spendAsync.error.toString(),
        );
        return false;
      }
      if (categoriesAsync.hasError) {
        state = state.copyWith(
          isExporting: false,
          errorMessage: categoriesAsync.error.toString(),
        );
        return false;
      }
      if (expensesAsync.hasError) {
        state = state.copyWith(
          isExporting: false,
          errorMessage: expensesAsync.error.toString(),
        );
        return false;
      }

      final filtered = spendForExportPeriod(
        spendAsync.requireValue,
        state.kind,
        state.period,
      );
      final categoriesById = <String, BudgetCategory>{
        for (final c in categoriesAsync.requireValue) c.id: c,
      };
      final expensesById = <String, Expense>{
        for (final e in expensesAsync.requireValue) e.id: e,
      };

      final csv = buildSpendCsv(
        transactions: filtered,
        categoriesById: categoriesById,
        expensesById: expensesById,
      );
      final stem = exportFileStem(state.kind, state.period);
      await _exporter.shareCsv(
        csv: csv,
        fileStem: stem,
        subject: l10n.exportCsvSubject(periodLabel()),
      );

      state = state.copyWith(isExporting: false);
      return true;
    } catch (e) {
      state = state.copyWith(isExporting: false, errorMessage: e.toString());
      return false;
    }
  }
}
