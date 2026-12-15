import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/income_category.dart';
import '../../../domain/models/income_source.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/amount_field.dart';
import '../../../widgets/cadence_picker.dart';
import '../view_model/income_form_view_model.dart';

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
  late final TextEditingController _name;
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
    _name = TextEditingController(text: existing?.name ?? '');
    _amount = TextEditingController(
      text: existing == null ? '' : existing.amount.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(incomeFormViewModelProvider(_args));
    final vm = ref.read(incomeFormViewModelProvider(_args).notifier);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final l10n = AppLocalizations.of(context);

    ref.listen(incomeFormViewModelProvider(_args), (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    });

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottom),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ui.isEditing ? l10n.editIncome : l10n.addIncome,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                decoration: InputDecoration(
                  labelText: l10n.name,
                  border: const OutlineInputBorder(),
                ),
                onChanged: vm.setName,
                validator: vm.validateName,
              ),
              const SizedBox(height: 12),
              AmountField(controller: _amount),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey(ui.categoryId),
                initialValue: ui.categoryId.isEmpty ? null : ui.categoryId,
                decoration: InputDecoration(
                  labelText: l10n.incomeCategory,
                  border: const OutlineInputBorder(),
                ),
                items: ui.categories
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(c.name),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) vm.setCategoryId(v);
                },
                validator: (v) =>
                    (v == null || v.isEmpty) ? l10n.required : null,
              ),
              const SizedBox(height: 12),
              CadencePicker(
                value: ui.cadence,
                onChanged: vm.setCadence,
              ),
              if (ui.showDatePicker) ...[
                const SizedBox(height: 12),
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
              const SizedBox(height: 16),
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
          ),
        ),
      ),
    );
  }
}
