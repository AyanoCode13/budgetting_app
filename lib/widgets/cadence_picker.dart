import 'package:flutter/material.dart';

import '../domain/models/cadence.dart';
import '../l10n/app_localizations.dart';
import '../l10n/cadence_l10n.dart';

/// Cadence picker via bottom sheet — avoids [DropdownButtonFormField] freezes
/// inside expense/income [AlertDialog]s.
class CadencePicker extends StatelessWidget {
  const CadencePicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final Cadence value;
  final ValueChanged<Cadence> onChanged;

  Future<void> _open(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<Cadence>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final c in Cadence.values)
                ListTile(
                  title: Text(c.localize(l10n)),
                  selected: c == value,
                  trailing: c == value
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
        child: Text(value.localize(l10n)),
      ),
    );
  }
}
