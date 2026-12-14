import '../domain/models/cadence.dart';
import 'app_localizations.dart';

extension CadenceL10n on Cadence {
  String localize(AppLocalizations l10n) => switch (this) {
        Cadence.weekly => l10n.cadenceWeekly,
        Cadence.biweekly => l10n.cadenceBiweekly,
        Cadence.monthly => l10n.cadenceMonthly,
        Cadence.quarterly => l10n.cadenceQuarterly,
        Cadence.yearly => l10n.cadenceYearly,
        Cadence.oneTime => l10n.cadenceOneTime,
      };
}
