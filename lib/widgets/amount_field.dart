import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../features/settings/view_model/settings_view_model.dart';
import '../l10n/app_localizations.dart';

class AmountField extends ConsumerWidget {
  const AmountField({
    super.key,
    required this.controller,
    this.label,
  });

  final TextEditingController controller;
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsViewModelProvider);
    final symbol = NumberFormat.simpleCurrency(
      name: settings.currencyCode,
      locale: settings.localeName,
    ).currencySymbol;

    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      decoration: InputDecoration(
        labelText: label ?? l10n.amount,
        prefixText: '$symbol ',
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        final parsed = double.tryParse(value ?? '');
        if (parsed == null) return l10n.amountInvalid;
        if (parsed < 0) return l10n.amountNegative;
        return null;
      },
    );
  }
}
