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
  });

  final String id;
  final String userId;
  final String categoryId;
  final String name;
  final double amount;
  final Cadence cadence;
  final DateTime? occursOn;
  final String? notes;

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
    );
  }

  Map<String, dynamic> toInsertJson() => {
        'category_id': categoryId,
        'name': name,
        'amount': amount,
        'cadence': cadence.apiValue,
        if (occursOn != null) 'occurs_on': _formatDate(occursOn!),
        if (notes != null && notes!.isNotEmpty) 'notes': notes,
      };

  Map<String, dynamic> toUpdateJson() => {
        'category_id': categoryId,
        'name': name,
        'amount': amount,
        'cadence': cadence.apiValue,
        'occurs_on': occursOn == null ? null : _formatDate(occursOn!),
        'notes': notes,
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
    bool clearOccursOn = false,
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
