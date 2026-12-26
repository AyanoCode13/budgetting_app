class PremiumStatus {
  const PremiumStatus({
    required this.premiumStatus,
    required this.active,
    this.premiumUntil,
  });

  final String premiumStatus;
  final bool active;
  final DateTime? premiumUntil;

  factory PremiumStatus.fromJson(Map<String, dynamic> json) {
    return PremiumStatus(
      premiumStatus: json['premiumStatus'] as String? ??
          json['premium_status'] as String? ??
          'free',
      active: json['active'] as bool? ??
          (json['premium_status'] as String? ?? json['premiumStatus']) ==
              'active',
      premiumUntil: _parseDate(json['premiumUntil'] ?? json['premium_until']),
    );
  }

  factory PremiumStatus.free() =>
      const PremiumStatus(premiumStatus: 'free', active: false);
}

class BankInstitution {
  const BankInstitution({required this.id, required this.name, this.logo});

  final String id;
  final String name;
  final String? logo;

  factory BankInstitution.fromJson(Map<String, dynamic> json) {
    return BankInstitution(
      id: json['id'] as String,
      name: json['name'] as String,
      logo: json['logo'] as String?,
    );
  }
}

class BankConnection {
  const BankConnection({
    required this.id,
    required this.institutionId,
    required this.status,
    this.institutionName,
  });

  final String id;
  final String institutionId;
  final String? institutionName;
  final String status;

  factory BankConnection.fromJson(Map<String, dynamic> json) {
    return BankConnection(
      id: json['id'] as String,
      institutionId: json['institution_id'] as String,
      institutionName: json['institution_name'] as String?,
      status: json['status'] as String? ?? 'pending',
    );
  }
}

class BankAccount {
  const BankAccount({
    required this.id,
    required this.connectionId,
    this.name,
    this.ibanLast4,
    this.currency,
  });

  final String id;
  final String connectionId;
  final String? name;
  final String? ibanLast4;
  final String? currency;

  factory BankAccount.fromJson(Map<String, dynamic> json) {
    return BankAccount(
      id: json['id'] as String,
      connectionId: json['connection_id'] as String,
      name: json['name'] as String?,
      ibanLast4: json['iban_last4'] as String?,
      currency: json['currency'] as String?,
    );
  }
}

class BankInboxTransaction {
  const BankInboxTransaction({
    required this.id,
    required this.amount,
    required this.bookedOn,
    required this.direction,
    required this.reviewStatus,
    this.currency,
    this.merchant,
    this.description,
    this.suggestedCategoryId,
    this.confidence,
  });

  final String id;
  final double amount;
  final DateTime bookedOn;
  final String direction;
  final String reviewStatus;
  final String? currency;
  final String? merchant;
  final String? description;
  final String? suggestedCategoryId;
  final double? confidence;

  bool get isDebit => direction == 'debit';

  factory BankInboxTransaction.fromJson(Map<String, dynamic> json) {
    return BankInboxTransaction(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      bookedOn: DateTime.parse(json['booked_on'] as String),
      direction: json['direction'] as String,
      reviewStatus: json['review_status'] as String? ?? 'pending',
      currency: json['currency'] as String?,
      merchant: json['merchant'] as String?,
      description: json['description'] as String?,
      suggestedCategoryId: json['suggested_category_id'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble(),
    );
  }
}

DateTime? _parseDate(Object? value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}
