import 'cadence.dart';

class SavingGoal {
  const SavingGoal({
    required this.id,
    required this.userId,
    required this.name,
    this.targetAmount,
    required this.periodicAmount,
    required this.cadence,
    this.targetDate,
  });

  final String id;
  final String userId;
  final String name;
  final double? targetAmount;
  final double periodicAmount;
  final Cadence cadence;
  final DateTime? targetDate;

  factory SavingGoal.fromJson(Map<String, dynamic> json) {
    return SavingGoal(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      targetAmount: _optionalDouble(json['target_amount']),
      periodicAmount: _toDouble(json['periodic_amount']),
      cadence: Cadence.fromApi(json['cadence'] as String),
      targetDate: _parseDate(json['target_date'] as String?),
    );
  }

  Map<String, dynamic> toCacheJson() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'target_amount': targetAmount,
        'periodic_amount': periodicAmount,
        'cadence': cadence.apiValue,
        'target_date': targetDate == null ? null : _formatDate(targetDate!),
      };

  Map<String, dynamic> toInsertJson() => {
        'name': name,
        if (targetAmount != null) 'target_amount': targetAmount,
        'periodic_amount': periodicAmount,
        'cadence': cadence.apiValue,
        if (targetDate != null) 'target_date': _formatDate(targetDate!),
      };

  Map<String, dynamic> toUpdateJson() => {
        'name': name,
        'target_amount': targetAmount,
        'periodic_amount': periodicAmount,
        'cadence': cadence.apiValue,
        'target_date': targetDate == null ? null : _formatDate(targetDate!),
      };

  SavingGoal copyWith({
    String? id,
    String? userId,
    String? name,
    double? targetAmount,
    bool clearTargetAmount = false,
    double? periodicAmount,
    Cadence? cadence,
    DateTime? targetDate,
    bool clearTargetDate = false,
  }) {
    return SavingGoal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      targetAmount:
          clearTargetAmount ? null : (targetAmount ?? this.targetAmount),
      periodicAmount: periodicAmount ?? this.periodicAmount,
      cadence: cadence ?? this.cadence,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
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