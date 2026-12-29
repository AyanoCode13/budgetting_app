import 'package:budget_planner/domain/models/cadence.dart';
import 'package:budget_planner/domain/models/expense.dart';
import 'package:budget_planner/domain/models/spend_transaction.dart';
import 'package:budget_planner/domain/reminder_math.dart';
import 'package:budget_planner/domain/spend_occurrence.dart';
import 'package:flutter_test/flutter_test.dart';

Expense _expense({
  Cadence cadence = Cadence.monthly,
  DateTime? occursOn,
  int? dueDay,
  bool timeSensitive = true,
  int notifyDaysBefore = 3,
}) {
  return Expense(
    id: 'e1',
    userId: 'u1',
    categoryId: 'c1',
    name: 'Rent',
    amount: 1000,
    cadence: cadence,
    occursOn: occursOn,
    timeSensitive: timeSensitive,
    notifyDaysBefore: notifyDaysBefore,
    dueDay: dueDay,
  );
}

void main() {
  group('nextDueDate', () {
    test('one-time returns occurs_on when upcoming', () {
      final due = nextDueDate(
        _expense(
          cadence: Cadence.oneTime,
          occursOn: DateTime(2026, 4, 10),
        ),
        DateTime(2026, 4, 1),
      );
      expect(due, DateTime(2026, 4, 10));
    });

    test('one-time returns null when past', () {
      final due = nextDueDate(
        _expense(
          cadence: Cadence.oneTime,
          occursOn: DateTime(2026, 3, 10),
        ),
        DateTime(2026, 4, 1),
      );
      expect(due, isNull);
    });

    test('monthly uses due_day in current month when still upcoming', () {
      final due = nextDueDate(
        _expense(dueDay: 15),
        DateTime(2026, 4, 1),
      );
      expect(due, DateTime(2026, 4, 15));
    });

    test('monthly rolls to next month when due_day already passed', () {
      final due = nextDueDate(
        _expense(dueDay: 5),
        DateTime(2026, 4, 10),
      );
      expect(due, DateTime(2026, 5, 5));
    });

    test('weekly advances from anchor', () {
      final due = nextDueDate(
        _expense(
          cadence: Cadence.weekly,
          occursOn: DateTime(2026, 4, 1), // Wednesday
        ),
        DateTime(2026, 4, 8),
      );
      expect(due, DateTime(2026, 4, 8));
    });

    test('yearly crosses year boundary', () {
      final due = nextDueDate(
        _expense(cadence: Cadence.yearly, dueDay: 15),
        DateTime(2026, 4, 20),
      );
      expect(due, DateTime(2027, 4, 15));
    });
  });

  group('notifyAtFor', () {
    test('subtracts lead days from due date', () {
      final at = notifyAtFor(
        _expense(dueDay: 15, notifyDaysBefore: 3),
        DateTime(2026, 4, 1),
      );
      expect(at, DateTime(2026, 4, 12));
    });

    test('returns null when not time sensitive', () {
      final at = notifyAtFor(
        _expense(timeSensitive: false, dueDay: 15),
        DateTime(2026, 4, 1),
      );
      expect(at, isNull);
    });
  });

  group('dueSoon', () {
    test('includes expenses within window sorted by due date', () {
      final items = dueSoon(
        [
          _expense(dueDay: 10, notifyDaysBefore: 1),
          _expense(
            cadence: Cadence.oneTime,
            occursOn: DateTime(2026, 4, 5),
            notifyDaysBefore: 0,
          ),
          _expense(timeSensitive: false, dueDay: 3),
        ],
        DateTime(2026, 4, 1),
        windowDays: 14,
      );
      expect(items.length, 2);
      expect(items.first.dueDate, DateTime(2026, 4, 5));
      expect(items.first.daysUntilDue, 4);
      expect(items.last.dueDate, DateTime(2026, 4, 10));
    });

    test('excludes occurrences already paid', () {
      final rent = _expense(dueDay: 10, notifyDaysBefore: 1);
      final items = dueSoon(
        [rent],
        DateTime(2026, 4, 1),
        windowDays: 14,
        transactions: [
          SpendTransaction(
            id: 't1',
            userId: 'u1',
            categoryId: 'c1',
            amount: 1000,
            spentOn: DateTime(2026, 4, 9),
            expenseId: rent.id,
          ),
        ],
      );
      expect(items, isEmpty);
    });
  });

  group('isOccurrencePaid', () {
    test('matches linked spend within slack days', () {
      final expense = _expense(dueDay: 15);
      final due = DateTime(2026, 4, 15);
      expect(
        isOccurrencePaid(
          expense,
          due,
          [
            SpendTransaction(
              id: 't1',
              userId: 'u1',
              categoryId: 'c1',
              amount: 1000,
              spentOn: DateTime(2026, 4, 13),
              expenseId: 'e1',
            ),
          ],
        ),
        isTrue,
      );
      expect(
        isOccurrencePaid(
          expense,
          due,
          [
            SpendTransaction(
              id: 't2',
              userId: 'u1',
              categoryId: 'c1',
              amount: 1000,
              spentOn: DateTime(2026, 4, 1),
              expenseId: 'e1',
            ),
          ],
        ),
        isFalse,
      );
    });
  });
}
