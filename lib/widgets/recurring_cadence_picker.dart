import 'package:flutter/material.dart';

import '../domain/models/cadence.dart';
import '../l10n/app_localizations.dart';
import '../l10n/cadence_l10n.dart';

/// Cadence dropdown without one-time (for recurring savings contributions).
class RecurringCadencePicker extends StatelessWidget {
  const RecurringCadencePicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final Cadence value;
  final ValueChanged<Cadence> onChanged;

  static const _recurring = [
    Cadence.weekly,
    Cadence.biweekly,
    Cadence.monthly,
    Cadence.quarterly,
    Cadence.yearly,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selected = _recurring.contains(value) ? value : Cadence.monthly;
    return DropdownButtonFormField<Cadence>(
      key: ValueKey(selected),
      initialValue: selected,
      decoration: InputDecoration(
        labelText: l10n.cadence,
        border: const OutlineInputBorder(),
      ),
      items: _recurring
          .map(
            (c) => DropdownMenuItem(
              value: c,
              child: Text(c.localize(l10n)),
            ),
          )
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}