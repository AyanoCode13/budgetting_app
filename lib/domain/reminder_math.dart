import 'models/cadence.dart';
import 'models/expense.dart';
import 'models/spend_transaction.dart';
import 'spend_occurrence.dart';

class DueSoonItem {
  const DueSoonItem({
    required this.expense,
    required this.dueDate,
    required this.daysUntilDue,
    required this.notifyAt,
  });

  final Expense expense;
  final DateTime dueDate;
  final int daysUntilDue;
  final DateTime notifyAt;
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

DateTime _clampDay(int year, int month, int day) {
  final maxDay = _daysInMonth(year, month);
  return DateTime(year, month, day.clamp(1, maxDay));
}

/// Next due date on or after [from] (date-only comparison).
DateTime? nextDueDate(Expense expense, DateTime from) {
  final start = _dateOnly(from);

  switch (expense.cadence) {
    case Cadence.oneTime:
      final occurs = expense.occursOn;
      if (occurs == null) return null;
      final due = _dateOnly(occurs);
      return due.isBefore(start) ? null : due;

    case Cadence.weekly:
    case Cadence.biweekly:
      final stepDays = expense.cadence == Cadence.weekly ? 7 : 14;
      final anchor = _dateOnly(expense.occursOn ?? start);
      var due = anchor;
      while (due.isBefore(start)) {
        due = due.add(Duration(days: stepDays));
      }
      return due;

    case Cadence.monthly:
      return _nextDayOfMonth(start, expense.dueDay ?? start.day, everyMonths: 1);

    case Cadence.quarterly:
      return _nextDayOfMonth(start, expense.dueDay ?? start.day, everyMonths: 3);

    case Cadence.yearly:
      return _nextDayOfMonth(start, expense.dueDay ?? start.day, everyMonths: 12);
  }
}

DateTime _nextDayOfMonth(
  DateTime start,
  int dueDay, {
  required int everyMonths,
}) {
  var year = start.year;
  var month = start.month;
  var candidate = _clampDay(year, month, dueDay);
  if (!candidate.isBefore(start)) return candidate;

  // Advance by cadence step until on/after start.
  do {
    month += everyMonths;
    while (month > 12) {
      month -= 12;
      year += 1;
    }
    candidate = _clampDay(year, month, dueDay);
  } while (candidate.isBefore(start));
  return candidate;
}

DateTime? notifyAtFor(Expense expense, DateTime from) {
  if (!expense.timeSensitive) return null;
  final due = nextDueDate(expense, from);
  if (due == null) return null;
  final lead = expense.notifyDaysBefore ?? 0;
  return due.subtract(Duration(days: lead));
}

/// Expenses that are time-sensitive and due within [windowDays] (inclusive).
///
/// When [transactions] is provided, occurrences already marked paid are omitted.
List<DueSoonItem> dueSoon(
  List<Expense> expenses,
  DateTime now, {
  int windowDays = 14,
  List<SpendTransaction> transactions = const [],
}) {
  final today = _dateOnly(now);
  final items = <DueSoonItem>[];

  for (final expense in expenses) {
    if (!expense.timeSensitive) continue;
    final due = nextDueDate(expense, today);
    if (due == null) continue;
    final daysUntil = due.difference(today).inDays;
    if (daysUntil < 0 || daysUntil > windowDays) continue;
    if (transactions.isNotEmpty &&
        isOccurrencePaid(expense, due, transactions)) {
      continue;
    }
    final notifyAt = due.subtract(
      Duration(days: expense.notifyDaysBefore ?? 0),
    );
    items.add(
      DueSoonItem(
        expense: expense,
        dueDate: due,
        daysUntilDue: daysUntil,
        notifyAt: notifyAt,
      ),
    );
  }

  items.sort((a, b) => a.dueDate.compareTo(b.dueDate));
  return items;
}
