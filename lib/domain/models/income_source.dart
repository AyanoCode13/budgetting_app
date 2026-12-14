import 'cadence.dart';

class IncomeSource {
  const IncomeSource({
    required this.id,
    required this.userId,
    required this.name,
    required this.amount,
    required this.cadence,
    this.startsOn,
  });

  final String id;
  final String userId;
  final String name;
  final double amount;
  final Cadence cadence;
  final DateTime? startsOn;

  factory IncomeSource.fromJson(Map<String, dynamic> json) {
    return IncomeSource(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      amount: _toDouble(json['amount']),
      cadence: Cadence.fromApi(json['cadence'] as String),
      startsOn: _parseDate(json['starts_on'] as String?),
    );
  }

  Map<String, dynamic> toInsertJson() => {
        'name': name,
        'amount': amount,
        'cadence': cadence.apiValue,
        if (startsOn != null) 'starts_on': _formatDate(startsOn!),
      };

  Map<String, dynamic> toUpdateJson() => {
        'name': name,
        'amount': amount,
        'cadence': cadence.apiValue,
        'starts_on': startsOn == null ? null : _formatDate(startsOn!),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

  IncomeSource copyWith({
    String? id,
    String? userId,
    String? name,
    double? amount,
    Cadence? cadence,
    DateTime? startsOn,
    bool clearStartsOn = false,
  }) {
    return IncomeSource(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      cadence: cadence ?? this.cadence,
      startsOn: clearStartsOn ? null : (startsOn ?? this.startsOn),
    );
  }
}

double _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.parse(value);
  throw ArgumentError('Cannot parse amount: $value');
}

DateTime? _parseDate(String? value) {
  if (value == null || value.isEmpty) return null;
  return DateTime.parse(value);
}

String _formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
