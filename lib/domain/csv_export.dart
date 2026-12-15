import 'budget_math.dart';
import 'models/category.dart';
import 'models/expense.dart';
import 'models/spend_transaction.dart';

enum ExportPeriodKind { month, year }

/// Filters spend rows for a calendar month (`yyyy-MM`) or year (`yyyy`).
List<SpendTransaction> spendForExportPeriod(
  List<SpendTransaction> transactions,
  ExportPeriodKind kind,
  DateTime period,
) {
  if (kind == ExportPeriodKind.month) {
    return transactions.where((tx) => spentInMonth(tx.spentOn, period)).toList()
      ..sort((a, b) => a.spentOn.compareTo(b.spentOn));
  }
  return transactions.where((tx) => tx.spentOn.year == period.year).toList()
    ..sort((a, b) => a.spentOn.compareTo(b.spentOn));
}

String categoryPathLabel(
  BudgetCategory? category,
  Map<String, BudgetCategory> byId,
) {
  if (category == null) return '';
  if (category.parentId == null) return category.name;
  final parent = byId[category.parentId!];
  if (parent == null) return category.name;
  return '${parent.name} > ${category.name}';
}

/// RFC-style CSV for actual spend (taxes / spreadsheets).
String buildSpendCsv({
  required List<SpendTransaction> transactions,
  required Map<String, BudgetCategory> categoriesById,
  required Map<String, Expense> expensesById,
}) {
  final buffer = StringBuffer();
  buffer.writeln(
    _csvRow(['date', 'amount', 'category', 'linked_expense', 'notes']),
  );
  for (final tx in transactions) {
    final category = categoriesById[tx.categoryId];
    final expense =
        tx.expenseId == null ? null : expensesById[tx.expenseId!];
    buffer.writeln(
      _csvRow([
        _formatDate(tx.spentOn),
        tx.amount.toStringAsFixed(2),
        categoryPathLabel(category, categoriesById),
        expense?.name ?? '',
        tx.notes ?? '',
      ]),
    );
  }
  return buffer.toString();
}

String exportFileStem(ExportPeriodKind kind, DateTime period) {
  if (kind == ExportPeriodKind.month) {
    final m = period.month.toString().padLeft(2, '0');
    return 'budget_spend_${period.year}-$m';
  }
  return 'budget_spend_${period.year}';
}

String _formatDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

String _csvRow(List<String> fields) => fields.map(_escapeCsv).join(',');

String _escapeCsv(String value) {
  if (value.contains(',') ||
      value.contains('"') ||
      value.contains('\n') ||
      value.contains('\r')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}
