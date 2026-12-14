enum Cadence {
  weekly,
  biweekly,
  monthly,
  quarterly,
  yearly,
  oneTime;

  String get apiValue => switch (this) {
        Cadence.weekly => 'weekly',
        Cadence.biweekly => 'biweekly',
        Cadence.monthly => 'monthly',
        Cadence.quarterly => 'quarterly',
        Cadence.yearly => 'yearly',
        Cadence.oneTime => 'one_time',
      };

  String get label => switch (this) {
        Cadence.weekly => 'Weekly',
        Cadence.biweekly => 'Biweekly',
        Cadence.monthly => 'Monthly',
        Cadence.quarterly => 'Quarterly',
        Cadence.yearly => 'Yearly',
        Cadence.oneTime => 'One-time',
      };

  static Cadence fromApi(String value) => switch (value) {
        'weekly' => Cadence.weekly,
        'biweekly' => Cadence.biweekly,
        'monthly' => Cadence.monthly,
        'quarterly' => Cadence.quarterly,
        'yearly' => Cadence.yearly,
        'one_time' => Cadence.oneTime,
        _ => throw ArgumentError('Unknown cadence: $value'),
      };
}
