import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/saving_contribution.dart';
import '../../../domain/models/saving_goal.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/amount_field.dart';
import '../view_model/saving_contribution_form_view_model.dart';

class SavingContributionFormView extends ConsumerStatefulWidget {
  const SavingContributionFormView({
    super.key,
    required this.goal,
    this.existing,
  });

  final SavingGoal goal;
  final SavingContribution? existing;

  @override
  ConsumerState<SavingContributionFormView> createState() =>
      _SavingContributionFormViewState();
}

class _SavingContributionFormViewState
    extends ConsumerState<SavingContributionFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  late final SavingContributionFormArgs _args;

  @override
  void initState() {
    super.initState();
    _args = SavingContributionFormArgs(
      goal: widget.goal,
      existing: widget.existing,
    );
    final existing = widget.existing;
    _amount = TextEditingController(
      text: existing == null
          ? widget.goal.periodicAmount.toStringAsFixed(2)
          : existing.amount.toStringAsFixed(2),
    );
    _notes = TextEditingController(text: existing?.notes ?? '');
  }

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(savingContributionFormViewModelProvider(_args));
    final vm =
        ref.read(savingContributionFormViewModelProvider(_args).notifier);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final l10n = AppLocalizations.of(context);

    ref.listen(savingContributionFormViewModelProvider(_args),
        (previous, next) {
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
                ui.isEditing
                    ? l10n.editContribution
                    : l10n.logContribution,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                widget.goal.name,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 16),
              AmountField(controller: _amount),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${ui.contributedOn.year}-'
                  '${ui.contributedOn.month.toString().padLeft(2, '0')}-'
                  '${ui.contributedOn.day.toString().padLeft(2, '0')}',
                ),
                subtitle: Text(l10n.contributedOn),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: ui.contributedOn,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) vm.setContributedOn(picked);
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notes,
                decoration: InputDecoration(
                  labelText: l10n.notesOptional,
                  border: const OutlineInputBorder(),
                ),
                onChanged: vm.setNotes,
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: ui.isSaving
                    ? null
                    : () async {
                        if (!_formKey.currentState!.validate()) return;
                        vm.setAmountText(_amount.text);
                        vm.setNotes(_notes.text);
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
