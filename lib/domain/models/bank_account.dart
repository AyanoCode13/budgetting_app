class LinkedBankAccount {
  const LinkedBankAccount({
    required this.id,
    required this.name,
    this.connectionId,
    this.iban,
    this.currency,
    this.status,
  });

  final String id;
  final String name;
  final String? connectionId;
  final String? iban;
  final String? currency;
  final String? status;

  factory LinkedBankAccount.fromJson(Map<String, dynamic> json) {
    return LinkedBankAccount(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? json['account_name'] ?? json['iban'] ?? '')
          .toString(),
      connectionId: _optional(
        json['connection_id'] ?? json['bank_connection_id'],
      ),
      iban: _optional(json['iban'] ?? json['iban_last4']),
      currency: _optional(json['currency']),
      status: _optional(json['status']),
    );
  }
}

String? _optional(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}
