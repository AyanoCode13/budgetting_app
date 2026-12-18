import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/income_category.dart';
import '../../../domain/models/income_source.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/amount_field.dart';
import '../../../widgets/cadence_picker.dart';
import '../../../widgets/category_dropdown_field.dart';
import '../view_model/income_form_view_model.dart';

Future<void> showIncomeFormDialog(
  BuildContext context, {
  required List<IncomeCategory> categories,
  IncomeSource? existing,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => IncomeFormView(
      categories: categories,
      existing: existing,
    ),
  );
}

class IncomeFormView extends ConsumerStatefulWidget {
  const IncomeFormView({
    super.key,
    required this.categories,
    this.existing,
  });

  final List<IncomeCategory> categories;
  final IncomeSource? existing;

  @override
  ConsumerState<IncomeFormView> createState() => _IncomeFormViewState();
}

class _IncomeFormViewState extends ConsumerState<IncomeFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final IncomeFormArgs _args;

  @override
  void initState() {
    super.initState();
    _args = IncomeFormArgs(
      categories: widget.categories,
      existing: widget.existing,
    );
    final existing = widget.existing;
    _amount = TextEditingController(
      text: existing == null ? '' : existing.amount.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(incomeFormViewModelProvider(_args));
    final vm = ref.read(incomeFormViewModelProvider(_args).notifier);
    final l10n = AppLocalizations.of(context);

    ref.listen(incomeFormViewModelProvider(_args), (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    });

    return AlertDialog(
      title: Text(ui.isEditing ? l10n.editIncome : l10n.addIncome),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CategoryDropdownField(
                labelText: l10n.incomeCategory,
                value: ui.categoryId.isEmpty ? null : ui.categoryId,
                options: [
                  for (final c in ui.categories)
                    CategoryDropdownOption(id: c.id, label: c.name),
                ],
                onChanged: vm.setCategoryId,
                validator: (v) =>
                    (v == null || v.isEmpty) ? l10n.required : null,
              ),
              const SizedBox(height: 12),
              AmountField(controller: _amount),
              const SizedBox(height: 12),
              CadencePicker(
                value: ui.cadence,
                onChanged: vm.setCadence,
              ),
              if (ui.showDatePicker) ...[
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    ui.startsOn == null
                        ? l10n.pickDate
                        : '${ui.startsOn!.year}-'
                            '${ui.startsOn!.month.toString().padLeft(2, '0')}-'
                            '${ui.startsOn!.day.toString().padLeft(2, '0')}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: ui.startsOn ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) vm.setStartsOn(picked);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: ui.isSaving
              ? null
              : () async {
                  if (!_formKey.currentState!.validate()) return;
                  vm.setAmountText(_amount.text);
                  final ok = await vm.save();
                  if (ok && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
          child: Text(ui.isSaving ? l10n.saving : l10n.save),
        ),
      ],
    );
  }
}
