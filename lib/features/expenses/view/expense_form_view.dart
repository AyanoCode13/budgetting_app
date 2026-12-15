import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/category.dart';
import '../../../domain/models/expense.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/amount_field.dart';
import '../../../widgets/cadence_picker.dart';
import '../view_model/expense_form_view_model.dart';

class ExpenseFormView extends ConsumerStatefulWidget {
  const ExpenseFormView({
    super.key,
    required this.categories,
    this.existing,
  });

  final List<BudgetCategory> categories;
  final Expense? existing;

  @override
  ConsumerState<ExpenseFormView> createState() => _ExpenseFormViewState();
}

class _ExpenseFormViewState extends ConsumerState<ExpenseFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  late final ExpenseFormArgs _args;

  @override
  void initState() {
    super.initState();
    _args = ExpenseFormArgs(
      categories: widget.categories,
      existing: widget.existing,
    );
    final existing = widget.existing;
    _name = TextEditingController(text: existing?.name ?? '');
    _amount = TextEditingController(
      text: existing == null ? '' : existing.amount.toStringAsFixed(2),
    );
    _notes = TextEditingController(text: existing?.notes ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(expenseFormViewModelProvider(_args));
    final vm = ref.read(expenseFormViewModelProvider(_args).notifier);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final l10n = AppLocalizations.of(context);

    ref.listen(expenseFormViewModelProvider(_args), (previous, next) {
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
                ui.isEditing ? l10n.editExpense : l10n.addExpense,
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
              CadencePicker(
                value: ui.cadence,
                onChanged: vm.setCadence,
              ),
              if (ui.showDatePicker) ...[
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    ui.occursOn == null
                        ? l10n.pickDate
                        : '${ui.occursOn!.year}-'
                            '${ui.occursOn!.month.toString().padLeft(2, '0')}-'
                            '${ui.occursOn!.day.toString().padLeft(2, '0')}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: ui.occursOn ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) vm.setOccursOn(picked);
                  },
                ),
              ],
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.timeSensitive),
                subtitle: Text(l10n.timeSensitiveHelp),
                value: ui.timeSensitive,
                onChanged: vm.setTimeSensitive,
              ),
              if (ui.timeSensitive) ...[
                DropdownButtonFormField<int>(
                  key: ValueKey('notify-${ui.notifyDaysBefore}'),
                  initialValue: ui.notifyDaysBefore,
                  decoration: InputDecoration(
                    labelText: l10n.notifyDaysBefore,
                    border: const OutlineInputBorder(),
                  ),
                  items: notifyLeadOptions
                      .map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Text(l10n.notifyDaysOption(d)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) vm.setNotifyDaysBefore(v);
                  },
                ),
                if (ui.showDueDay) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    key: ValueKey('due-${ui.dueDay}'),
                    initialValue: ui.dueDay,
                    decoration: InputDecoration(
                      labelText: l10n.dueDayOfMonth,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (var d = 1; d <= 28; d++)
                        DropdownMenuItem(
                          value: d,
                          child: Text(l10n.dueDayOption(d)),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) vm.setDueDay(v);
                    },
                  ),
                ],
                if (ui.showWeeklyAnchor) ...[
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      ui.occursOn == null
                          ? l10n.pickReminderAnchor
                          : l10n.reminderAnchorDate(
                              '${ui.occursOn!.year}-'
                              '${ui.occursOn!.month.toString().padLeft(2, '0')}-'
                              '${ui.occursOn!.day.toString().padLeft(2, '0')}',
                            ),
                    ),
                    trailing: const Icon(Icons.event_repeat),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: ui.occursOn ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) vm.setOccursOn(picked);
                    },
                  ),
                ],
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.notesOptional,
                  border: const OutlineInputBorder(),
                ),
                onChanged: vm.setNotes,
              ),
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
