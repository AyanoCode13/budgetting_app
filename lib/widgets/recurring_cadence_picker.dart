import 'package:flutter/material.dart';

import '../domain/models/cadence.dart';
import '../l10n/app_localizations.dart';
import '../l10n/cadence_l10n.dart';

/// Cadence picker without one-time (for recurring savings contributions).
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

  Future<void> _open(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final selected = _recurring.contains(value) ? value : Cadence.monthly;
    final picked = await showModalBottomSheet<Cadence>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final c in _recurring)
                ListTile(
                  title: Text(c.localize(l10n)),
                  selected: c == selected,
                  trailing: c == selected
                      ? Icon(
                          Icons.check,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () => Navigator.of(context).pop(c),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selected = _recurring.contains(value) ? value : Cadence.monthly;
    return InkWell(
      onTap: () => _open(context),
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.cadence,
          suffixIcon: IconButton(
            icon: const Icon(Icons.arrow_drop_down),
            tooltip: l10n.cadence,
            onPressed: () => _open(context),
          ),
        ),
        child: Text(selected.localize(l10n)),
      ),
    );
  }
}
