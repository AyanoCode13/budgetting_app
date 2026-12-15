class SpendTransaction {
  const SpendTransaction({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.amount,
    required this.spentOn,
    this.expenseId,
    this.notes,
  });

  final String id;
  final String userId;
  final String categoryId;
  final double amount;
  final DateTime spentOn;
  final String? expenseId;
  final String? notes;

  factory SpendTransaction.fromJson(Map<String, dynamic> json) {
    return SpendTransaction(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      categoryId: json['category_id'] as String,
      amount: _toDouble(json['amount']),
      spentOn: DateTime.parse(json['spent_on'] as String),
      expenseId: json['expense_id'] as String?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toInsertJson() => {
        'category_id': categoryId,
        'amount': amount,
        'spent_on': _formatDate(spentOn),
        'expense_id': ?expenseId,
        if (notes != null && notes!.isNotEmpty) 'notes': notes,
      };

  Map<String, dynamic> toUpdateJson() => {
        'category_id': categoryId,
        'amount': amount,
        'spent_on': _formatDate(spentOn),
        'expense_id': expenseId,
        'notes': notes,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

  SpendTransaction copyWith({
    String? id,
    String? userId,
    String? categoryId,
    double? amount,
    DateTime? spentOn,
    String? expenseId,
    String? notes,
    bool clearExpenseId = false,
    bool clearNotes = false,
  }) {
    return SpendTransaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      spentOn: spentOn ?? this.spentOn,
      expenseId: clearExpenseId ? null : (expenseId ?? this.expenseId),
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
