class SpendTransaction {
  const SpendTransaction({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.amount,
    required this.spentOn,
    this.expenseId,
    this.notes,
    this.receiptPath,
  });

  final String id;
  final String userId;
  final String categoryId;
  final double amount;
  final DateTime spentOn;
  final String? expenseId;
  final String? notes;

  /// Relative filename under the local receipts directory (device-only).
  final String? receiptPath;

  factory SpendTransaction.fromJson(Map<String, dynamic> json) {
    return SpendTransaction(
      id: json['id'] as String,
      // Optimistic local rows may omit user_id until sync.
      userId: (json['user_id'] as String?) ?? '',
      categoryId: json['category_id'] as String,
      amount: _toDouble(json['amount']),
      spentOn: DateTime.parse(json['spent_on'] as String),
      expenseId: json['expense_id'] as String?,
      notes: json['notes'] as String?,
      receiptPath: json['receipt_path'] as String?,
    );
  }

  Map<String, dynamic> toCacheJson() => {
        'id': id,
        'user_id': userId,
        'category_id': categoryId,
        'amount': amount,
        'spent_on': _formatDate(spentOn),
        'expense_id': expenseId,
        'notes': notes,
        'receipt_path': receiptPath,
      };

  Map<String, dynamic> toInsertJson({bool includeId = false}) => {
        if (includeId) 'id': id,
        'category_id': categoryId,
        'amount': amount,
        'spent_on': _formatDate(spentOn),
        'expense_id': ?expenseId,
        if (notes != null && notes!.isNotEmpty) 'notes': notes,
        'receipt_path': ?receiptPath,
      };

  Map<String, dynamic> toUpdateJson() => {
        'category_id': categoryId,
        'amount': amount,
        'spent_on': _formatDate(spentOn),
        'expense_id': expenseId,
        'notes': notes,
        'receipt_path': receiptPath,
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
    String? receiptPath,
    bool clearExpenseId = false,
    bool clearNotes = false,
    bool clearReceiptPath = false,
  }) {
    return SpendTransaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      spentOn: spentOn ?? this.spentOn,
      expenseId: clearExpenseId ? null : (expenseId ?? this.expenseId),
      notes: clearNotes ? null : (notes ?? this.notes),
      receiptPath:
          clearReceiptPath ? null : (receiptPath ?? this.receiptPath),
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
