import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/category.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/spend_transaction.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/amount_field.dart';
import '../view_model/spend_form_view_model.dart';

class SpendFormView extends ConsumerStatefulWidget {
  const SpendFormView({
    super.key,
    required this.categories,
    required this.expenses,
    this.existing,
  });

  final List<BudgetCategory> categories;
  final List<Expense> expenses;
  final SpendTransaction? existing;

  @override
  ConsumerState<SpendFormView> createState() => _SpendFormViewState();
}

class _SpendFormViewState extends ConsumerState<SpendFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  late final SpendFormArgs _args;

  @override
  void initState() {
    super.initState();
    _args = SpendFormArgs(
      categories: widget.categories,
      expenses: widget.expenses,
      existing: widget.existing,
    );
    final existing = widget.existing;
    _amount = TextEditingController(
      text: existing == null ? '' : existing.amount.toStringAsFixed(2),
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
    final ui = ref.watch(spendFormViewModelProvider(_args));
    final vm = ref.read(spendFormViewModelProvider(_args).notifier);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final l10n = AppLocalizations.of(context);

    ref.listen(spendFormViewModelProvider(_args), (previous, next) {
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
                ui.isEditing ? l10n.editSpend : l10n.logSpend,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              AmountField(controller: _amount),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey(ui.categoryId),
                initialValue: ui.categoryId,
                decoration: InputDecoration(
                  labelText: l10n.category,
                  border: const OutlineInputBorder(),
                ),
                items: ui.categoryOptions
                    .map(
                      (o) => DropdownMenuItem(
                        value: o.id,
                        child: Text(o.label),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) vm.setCategoryId(v);
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${ui.spentOn.year}-'
                  '${ui.spentOn.month.toString().padLeft(2, '0')}-'
                  '${ui.spentOn.day.toString().padLeft(2, '0')}',
                ),
                subtitle: Text(l10n.spentOn),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: ui.spentOn,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) vm.setSpentOn(picked);
                },
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String?>(
                key: ValueKey(ui.expenseId),
                initialValue: ui.expenseId,
                decoration: InputDecoration(
                  labelText: l10n.linkPlannedExpenseOptional,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.noLinkedExpense),
                  ),
                  ...ui.expenseOptions.map(
                    (o) => DropdownMenuItem<String?>(
                      value: o.id,
                      child: Text(o.label),
                    ),
                  ),
                ],
                onChanged: vm.setExpenseId,
              ),
              const SizedBox(height: 12),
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
