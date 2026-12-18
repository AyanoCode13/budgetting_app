import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../domain/models/category.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/spend_transaction.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/amount_field.dart';
import '../../../widgets/category_dropdown_field.dart';
import '../view_model/spend_form_view_model.dart';

class SpendFormView extends ConsumerStatefulWidget {
  const SpendFormView({
    super.key,
    required this.categories,
    required this.expenses,
    this.existing,
    this.prefillExpense,
  });

  final List<BudgetCategory> categories;
  final List<Expense> expenses;
  final SpendTransaction? existing;
  final Expense? prefillExpense;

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
      prefillExpense: widget.prefillExpense,
    );
    final existing = widget.existing;
    final prefill = widget.prefillExpense;
    final initialAmount = existing?.amount ?? prefill?.amount;
    _amount = TextEditingController(
      text: initialAmount == null ? '' : initialAmount.toStringAsFixed(2),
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
      final info = next.infoMessage;
      if (info != null && info != previous?.infoMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(info)),
        );
        vm.clearInfo();
      }
      if (next.amountText != previous?.amountText &&
          next.amountText != _amount.text) {
        _amount.text = next.amountText;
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
              if (widget.prefillExpense != null && !ui.isEditing) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.logSpendFor(widget.prefillExpense!.name),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
              const SizedBox(height: 16),
              AmountField(controller: _amount),
              const SizedBox(height: 12),
              CategoryDropdownField(
                labelText: l10n.category,
                value: ui.categoryId,
                options: [
                  for (final o in ui.categoryOptions)
                    CategoryDropdownOption(id: o.id, label: o.label),
                ],
                onChanged: vm.setCategoryId,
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
              Builder(
                builder: (context) {
                  String linkedLabel = l10n.noLinkedExpense;
                  for (final o in ui.expenseOptions) {
                    if (o.id == ui.expenseId) {
                      linkedLabel = o.label;
                      break;
                    }
                  }
                  Future<void> openLinkedPicker() async {
                    final picked = await showModalBottomSheet<Object>(
                      context: context,
                      showDragHandle: true,
                      builder: (context) {
                        return SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                title: Text(l10n.noLinkedExpense),
                                selected: ui.expenseId == null,
                                onTap: () => Navigator.of(context)
                                    .pop(const _ClearLinkedExpense()),
                              ),
                              for (final o in ui.expenseOptions)
                                ListTile(
                                  title: Text(o.label),
                                  selected: o.id == ui.expenseId,
                                  onTap: () =>
                                      Navigator.of(context).pop(o.id),
                                ),
                            ],
                          ),
                        );
                      },
                    );
                    if (!context.mounted || picked == null) return;
                    if (picked is _ClearLinkedExpense) {
                      vm.setExpenseId(null);
                      return;
                    }
                    final id = picked as String;
                    vm.setExpenseId(id);
                    if (_amount.text.trim().isEmpty) {
                      for (final expense in widget.expenses) {
                        if (expense.id == id) {
                          _amount.text = expense.amount.toStringAsFixed(2);
                          break;
                        }
                      }
                    }
                  }

                  return InkWell(
                    onTap: openLinkedPicker,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.linkPlannedExpenseOptional,
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.arrow_drop_down),
                          tooltip: l10n.linkPlannedExpenseOptional,
                          onPressed: openLinkedPicker,
                        ),
                      ),
                      child: Text(linkedLabel),
                    ),
                  );
                },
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
              const SizedBox(height: 12),
              Text(
                l10n.receipt,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              if (ui.receiptAbsolutePath != null && !kIsWeb)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(ui.receiptAbsolutePath!),
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                )
              else if (ui.hasReceipt)
                Text(
                  l10n.receiptAttached,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: ui.isScanning || ui.isSaving
                        ? null
                        : () => vm.scanReceipt(ImageSource.camera),
                    icon: ui.isScanning
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.photo_camera_outlined),
                    label: Text(l10n.scanReceipt),
                  ),
                  OutlinedButton.icon(
                    onPressed: ui.isScanning || ui.isSaving
                        ? null
                        : () => vm.scanReceipt(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(l10n.chooseReceipt),
                  ),
                  if (ui.hasReceipt)
                    TextButton.icon(
                      onPressed: ui.isScanning || ui.isSaving
                          ? null
                          : () => vm.removeReceipt(),
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l10n.removeReceipt),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: ui.isSaving || ui.isScanning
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

class _ClearLinkedExpense {
  const _ClearLinkedExpense();
}
