class PremiumEntitlement {
  const PremiumEntitlement({
    required this.status,
    this.premiumUntil,
  });

  /// Typical values: `free`, `active`, `premium`, `trialing`, `past_due`.
  final String status;
  final DateTime? premiumUntil;

  static const free = PremiumEntitlement(status: 'free');

  bool get isPremium {
    final normalized = status.trim().toLowerCase();
    final active = normalized == 'active' ||
        normalized == 'premium' ||
        normalized == 'trialing';
    if (!active) return false;
    final until = premiumUntil;
    if (until == null) return true;
    return until.toUtc().isAfter(DateTime.now().toUtc());
  }

  factory PremiumEntitlement.fromJson(Map<String, dynamic> json) {
    return PremiumEntitlement(
      status: (json['premium_status'] as String?)?.trim().isNotEmpty == true
          ? (json['premium_status'] as String).trim()
          : 'free',
      premiumUntil: _parseDate(json['premium_until']),
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
