import 'models/expense.dart';
import 'models/spend_transaction.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// True when a spend is linked to [expense] and logged near [dueDate].
bool isOccurrencePaid(
  Expense expense,
  DateTime dueDate,
  List<SpendTransaction> transactions, {
  int slackDays = 3,
}) {
  final due = _dateOnly(dueDate);
  final earliest = due.subtract(Duration(days: slackDays));
  final latest = due.add(Duration(days: slackDays));

  for (final tx in transactions) {
    if (tx.expenseId != expense.id) continue;
    final spent = _dateOnly(tx.spentOn);
    if (!spent.isBefore(earliest) && !spent.isAfter(latest)) {
      return true;
    }
  }
  return false;
}
