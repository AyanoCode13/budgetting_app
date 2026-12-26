class BankInboxTransaction {
  const BankInboxTransaction({
    required this.id,
    required this.amount,
    required this.currency,
    required this.bookedOn,
    required this.merchant,
    required this.reviewStatus,
    this.accountId,
    this.description,
    this.categoryId,
    this.confidence,
  });

  final String id;
  final double amount;
  final String currency;
  final DateTime bookedOn;
  final String merchant;
  final String reviewStatus;
  final String? accountId;
  final String? description;
  final String? categoryId;
  final double? confidence;

  bool get isPending => reviewStatus.toLowerCase() == 'pending';

  /// Debits become spend after confirmation. Credits stay in the inbox for v1.
  bool get isDebit => amount < 0;

  bool get isCredit => amount > 0;

  double get displayAmount => amount.abs();

  factory BankInboxTransaction.fromJson(Map<String, dynamic> json) {
    final merchant = _firstNonEmpty([
      json['merchant'],
      json['merchant_name'],
      json['description'],
      json['remittance_information'],
    ]);
    return BankInboxTransaction(
      id: (json['id'] ?? '').toString(),
      amount: _toDouble(json['amount']),
      currency: (json['currency'] ?? 'EUR').toString(),
      bookedOn: _parseDate(
            json['booked_on'] ?? json['booked_date'] ?? json['date'],
          ) ??
          DateTime.now(),
      merchant: merchant ?? '',
      reviewStatus: (json['review_status'] ?? json['status'] ?? 'pending')
          .toString(),
      accountId: _optional(json['account_id'] ?? json['bank_account_id']),
      description: _optional(json['description']),
      categoryId: _optional(
        json['category_id'] ?? json['suggested_category_id'],
      ),
      confidence: json['confidence'] == null
          ? null
          : _toDouble(json['confidence']),
    );
  }
}

String? _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    final text = value?.toString().trim() ?? '';
    if (text.isNotEmpty) return text;
  }
  return null;
}

String? _optional(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

double _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.parse(value);
  throw ArgumentError('Cannot parse number: $value');
}

DateTime? _parseDate(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}
