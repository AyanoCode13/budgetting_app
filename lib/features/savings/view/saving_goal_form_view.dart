import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/saving_goal.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/amount_field.dart';
import '../../../widgets/recurring_cadence_picker.dart';
import '../view_model/saving_goal_form_view_model.dart';

class SavingGoalFormView extends ConsumerStatefulWidget {
  const SavingGoalFormView({super.key, this.existing});

  final SavingGoal? existing;

  @override
  ConsumerState<SavingGoalFormView> createState() => _SavingGoalFormViewState();
}

class _SavingGoalFormViewState extends ConsumerState<SavingGoalFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _periodicAmount;
  late final TextEditingController _targetAmount;
  late final SavingGoalFormArgs _args;

  @override
  void initState() {
    super.initState();
    _args = SavingGoalFormArgs(existing: widget.existing);
    final existing = widget.existing;
    _name = TextEditingController(text: existing?.name ?? '');
    _periodicAmount = TextEditingController(
      text: existing == null ? '' : existing.periodicAmount.toStringAsFixed(2),
    );
    _targetAmount = TextEditingController(
      text: existing?.targetAmount == null
          ? ''
          : existing!.targetAmount!.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _periodicAmount.dispose();
    _targetAmount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(savingGoalFormViewModelProvider(_args));
    final vm = ref.read(savingGoalFormViewModelProvider(_args).notifier);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final l10n = AppLocalizations.of(context);

    ref.listen(savingGoalFormViewModelProvider(_args), (previous, next) {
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              ui.isEditing ? l10n.editSavingGoal : l10n.addSavingGoal,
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
            AmountField(
              controller: _periodicAmount,
              label: l10n.savingPeriodicAmount,
            ),
            const SizedBox(height: 12),
            RecurringCadencePicker(
              value: ui.cadence,
              onChanged: vm.setCadence,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _targetAmount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.savingTargetAmountOptional,
                border: const OutlineInputBorder(),
              ),
              validator: vm.validateTargetAmount,
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                ui.targetDate == null
                    ? l10n.savingTargetDateOptional
                    : '${ui.targetDate!.year}-'
                        '${ui.targetDate!.month.toString().padLeft(2, '0')}-'
                        '${ui.targetDate!.day.toString().padLeft(2, '0')}',
              ),
              subtitle: ui.targetDate != null
                  ? Text(l10n.savingTargetDateHelp)
                  : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (ui.targetDate != null)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => vm.setTargetDate(null),
                    ),
                  const Icon(Icons.calendar_today),
                ],
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: ui.targetDate ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) vm.setTargetDate(picked);
              },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: ui.isSaving
                  ? null
                  : () async {
                      if (!_formKey.currentState!.validate()) return;
                      vm.setPeriodicAmountText(_periodicAmount.text);
                      vm.setTargetAmountText(_targetAmount.text);
                      final ok = await vm.save();
                      if (ok && context.mounted) Navigator.of(context).pop();
                    },
              child: Text(ui.isSaving ? l10n.saving : l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}