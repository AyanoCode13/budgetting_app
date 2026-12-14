import 'package:flutter/material.dart';

import '../domain/models/cadence.dart';
import '../l10n/app_localizations.dart';
import '../l10n/cadence_l10n.dart';

class CadencePicker extends StatelessWidget {
  const CadencePicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final Cadence value;
  final ValueChanged<Cadence> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DropdownButtonFormField<Cadence>(
      key: ValueKey(value),
      initialValue: value,
      decoration: InputDecoration(
        labelText: l10n.cadence,
        border: const OutlineInputBorder(),
      ),
      items: Cadence.values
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
