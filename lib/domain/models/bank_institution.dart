class BankInstitution {
  const BankInstitution({
    required this.id,
    required this.name,
    this.logoUrl,
    this.countries = const [],
  });

  final String id;
  final String name;
  final String? logoUrl;
  final List<String> countries;

  factory BankInstitution.fromJson(Map<String, dynamic> json) {
    final countriesRaw = json['countries'];
    return BankInstitution(
      id: _string(json['id'] ?? json['institution_id']),
      name: _string(json['name'] ?? json['institution_name']),
      logoUrl: _optionalString(json['logo'] ?? json['logo_url']),
      countries: countriesRaw is List
          ? countriesRaw.map((e) => e.toString()).toList()
          : const [],
    );
  }
}

String _string(Object? value) => (value ?? '').toString();

String? _optionalString(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}
