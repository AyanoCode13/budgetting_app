import 'cadence.dart';

class Expense {
  const Expense({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.name,
    required this.amount,
    required this.cadence,
    this.occursOn,
    this.notes,
    this.timeSensitive = false,
    this.notifyDaysBefore,
    this.dueDay,
    this.goalAmount,
  });

  final String id;
  final String userId;
  final String categoryId;
  final String name;
  final double amount;
  final Cadence cadence;
  final DateTime? occursOn;
  final String? notes;
  final bool timeSensitive;
  final int? notifyDaysBefore;
  final int? dueDay;

  /// Optional savings target. Null when this planned item has no goal.
  final double? goalAmount;

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      categoryId: json['category_id'] as String,
      name: json['name'] as String,
      amount: _toDouble(json['amount']),
      cadence: Cadence.fromApi(json['cadence'] as String),
      occursOn: _parseDate(json['occurs_on'] as String?),
      notes: json['notes'] as String?,
      timeSensitive: json['time_sensitive'] as bool? ?? false,
      notifyDaysBefore: (json['notify_days_before'] as num?)?.toInt(),
      dueDay: (json['due_day'] as num?)?.toInt(),
      goalAmount: _optionalDouble(json['goal_amount']),
    );
  }

  Map<String, dynamic> toCacheJson() => {
    'id': id,
    'user_id': userId,
    'category_id': categoryId,
    'name': name,
    'amount': amount,
    'cadence': cadence.apiValue,
    'occurs_on': occursOn == null ? null : _formatDate(occursOn!),
    'notes': notes,
    'time_sensitive': timeSensitive,
    'notify_days_before': notifyDaysBefore,
    'due_day': dueDay,
    'goal_amount': goalAmount,
  };

  Map<String, dynamic> toInsertJson() => {
    'category_id': categoryId,
    'name': name,
    'amount': amount,
    'cadence': cadence.apiValue,
    if (occursOn != null) 'occurs_on': _formatDate(occursOn!),
    if (notes != null && notes!.isNotEmpty) 'notes': notes,
    'time_sensitive': timeSensitive,
    'notify_days_before': ?notifyDaysBefore,
    'due_day': ?dueDay,
    if (goalAmount != null) 'goal_amount': goalAmount,
  };

  Map<String, dynamic> toUpdateJson() => {
    'category_id': categoryId,
    'name': name,
    'amount': amount,
    'cadence': cadence.apiValue,
    'occurs_on': occursOn == null ? null : _formatDate(occursOn!),
    'notes': notes,
    'time_sensitive': timeSensitive,
    'notify_days_before': notifyDaysBefore,
    'due_day': dueDay,
    'goal_amount': goalAmount,
    'updated_at': DateTime.now().toUtc().toIso8601String(),
  };

  Expense copyWith({
    String? id,
    String? userId,
    String? categoryId,
    String? name,
    double? amount,
    Cadence? cadence,
    DateTime? occursOn,
    String? notes,
    bool? timeSensitive,
    int? notifyDaysBefore,
    int? dueDay,
    double? goalAmount,
    bool clearOccursOn = false,
    bool clearNotifyDaysBefore = false,
    bool clearDueDay = false,
    bool clearGoalAmount = false,
  }) {
    return Expense(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      cadence: cadence ?? this.cadence,
      occursOn: clearOccursOn ? null : (occursOn ?? this.occursOn),
      notes: notes ?? this.notes,
      timeSensitive: timeSensitive ?? this.timeSensitive,
      notifyDaysBefore: clearNotifyDaysBefore
          ? null
          : (notifyDaysBefore ?? this.notifyDaysBefore),
      dueDay: clearDueDay ? null : (dueDay ?? this.dueDay),
      goalAmount: clearGoalAmount ? null : (goalAmount ?? this.goalAmount),
    );
  }
}

double _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.parse(value);
  throw ArgumentError('Cannot parse amount: $value');
}

double? _optionalDouble(Object? value) {
  if (value == null) return null;
  return _toDouble(value);
}

DateTime? _parseDate(String? value) {
  if (value == null || value.isEmpty) return null;
  return DateTime.parse(value);
}

String _formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
