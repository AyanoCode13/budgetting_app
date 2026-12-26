class BankConnection {
  const BankConnection({
    required this.id,
    required this.institutionName,
    required this.status,
    this.institutionId,
    this.consentExpiresAt,
    this.requisitionId,
  });

  final String id;
  final String institutionName;
  final String status;
  final String? institutionId;
  final DateTime? consentExpiresAt;
  final String? requisitionId;

  factory BankConnection.fromJson(Map<String, dynamic> json) {
    return BankConnection(
      id: (json['id'] ?? '').toString(),
      institutionName:
          (json['institution_name'] ??
                  json['institution'] ??
                  json['name'] ??
                  '')
              .toString(),
      status: (json['status'] ?? '').toString(),
      institutionId: _optional(json['institution_id']),
      consentExpiresAt: _parseDate(
        json['consent_expires_at'] ?? json['consent_expiry'],
      ),
      requisitionId: _optional(
        json['provider_requisition_id'] ?? json['requisition_id'],
      ),
    );
  }
}

String? _optional(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

DateTime? _parseDate(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}
