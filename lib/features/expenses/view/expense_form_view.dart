import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/category.dart';
import '../../../domain/models/expense.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/amount_field.dart';
import '../../../widgets/cadence_picker.dart';
import '../../../widgets/category_dropdown_field.dart';
import '../../categories/view/category_form_view.dart';
import '../view_model/expense_form_view_model.dart';

Future<void> showExpenseFormDialog(
  BuildContext context, {
  required List<BudgetCategory> categories,
  Expense? existing,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) =>
        ExpenseFormView(categories: categories, existing: existing),
  );
}

class ExpenseFormView extends ConsumerStatefulWidget {
  const ExpenseFormView({super.key, required this.categories, this.existing});

  final List<BudgetCategory> categories;
  final Expense? existing;

  @override
  ConsumerState<ExpenseFormView> createState() => _ExpenseFormViewState();
}

class _ExpenseFormViewState extends ConsumerState<ExpenseFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late final TextEditingController _goalAmount;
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
    _goalAmount = TextEditingController(
      text: existing?.goalAmount == null
          ? ''
          : existing!.goalAmount!.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _goalAmount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(expenseFormViewModelProvider(_args));
    final vm = ref.read(expenseFormViewModelProvider(_args).notifier);
    final l10n = AppLocalizations.of(context);

    ref.listen(expenseFormViewModelProvider(_args), (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    });

    return AlertDialog(
      title: Text(ui.isEditing ? l10n.editExpense : l10n.addExpense),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CategoryDropdownField(
                key: ValueKey(ui.categoryId),
                labelText: l10n.category,
                value: ui.categoryId.isEmpty ? null : ui.categoryId,
                options: [
                  for (final c in ui.categoryOptions)
                    CategoryDropdownOption(
                      id: c.id,
                      label: c.label,
                      iconKey: c.iconKey,
                    ),
                ],
                onChanged: vm.setCategoryId,
                addCategoryLabel: l10n.addCategory,
                onAddCategory: () async {
                  final created = await showCategoryForm(context);
                  if (created == null) return;
                  vm.setCategoryId(created.id);
                },
                validator: (v) =>
                    (v == null || v.isEmpty) ? l10n.required : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.name,
                  hintText: l10n.expenseNameHint,
                ),
                onChanged: vm.setName,
              ),
              const SizedBox(height: 12),
              AmountField(controller: _amount),
              if (ui.showGoalField) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _goalAmount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.savingsGoal,
                    hintText: l10n.savingsGoalHint,
                  ),
                  onChanged: vm.setGoalAmountText,
                  validator: vm.validateGoalAmount,
                ),
              ],
              const SizedBox(height: 12),
              CadencePicker(value: ui.cadence, onChanged: vm.setCadence),
              if (ui.showDatePicker) ...[
                const SizedBox(height: 8),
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
                  vm.setName(_name.text);
                  vm.setAmountText(_amount.text);
                  vm.setGoalAmountText(_goalAmount.text);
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
