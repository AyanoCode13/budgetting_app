class SavingContribution {
  const SavingContribution({
    required this.id,
    required this.userId,
    required this.goalId,
    required this.amount,
    required this.contributedOn,
    this.notes,
  });

  final String id;
  final String userId;
  final String goalId;
  final double amount;
  final DateTime contributedOn;
  final String? notes;

  factory SavingContribution.fromJson(Map<String, dynamic> json) {
    return SavingContribution(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      goalId: json['goal_id'] as String,
      amount: _toDouble(json['amount']),
      contributedOn: DateTime.parse(json['contributed_on'] as String),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toCacheJson() => {
        'id': id,
        'user_id': userId,
        'goal_id': goalId,
        'amount': amount,
        'contributed_on': _formatDate(contributedOn),
        'notes': notes,
      };

  Map<String, dynamic> toInsertJson() => {
        'goal_id': goalId,
        'amount': amount,
        'contributed_on': _formatDate(contributedOn),
        if (notes != null && notes!.isNotEmpty) 'notes': notes,
      };

  Map<String, dynamic> toUpdateJson() => {
        'goal_id': goalId,
        'amount': amount,
        'contributed_on': _formatDate(contributedOn),
        'notes': notes,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

  SavingContribution copyWith({
    String? id,
    String? userId,
    String? goalId,
    double? amount,
    DateTime? contributedOn,
    String? notes,
    bool clearNotes = false,
  }) {
    return SavingContribution(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      goalId: goalId ?? this.goalId,
      amount: amount ?? this.amount,
      contributedOn: contributedOn ?? this.contributedOn,
      notes: clearNotes ? null : (notes ?? this.notes),
    );
  }
}

double _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.parse(value);
  throw ArgumentError('Cannot parse amount: $value');
}

String _formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
