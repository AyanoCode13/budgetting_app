import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/expense.dart';
import '../../../l10n/app_localizations.dart';
import '../view_model/expense_list_view_model.dart';
import 'expense_form_view.dart';

class ExpensesView extends ConsumerWidget {
  const ExpensesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(expenseListViewModelProvider);
    final vm = ref.read(expenseListViewModelProvider.notifier);
    final l10n = AppLocalizations.of(context);

    ref.listen(expenseListViewModelProvider, (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        vm.clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.expenses)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, ref),
        child: const Icon(Icons.add),
      ),
      body: ui.groups.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.errorGeneric(e.toString()))),
        data: (groups) {
          if (groups.isEmpty) {
            return Center(child: Text(l10n.addExpenseHint));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final group = groups[index];
              return ExpansionTile(
                initiallyExpanded: true,
                title: Text(group.title),
                children: group.items
                    .map(
                      (item) => ListTile(
                        leading: item.expense.timeSensitive
                            ? Icon(
                                Icons.notifications_active_outlined,
                                color: Theme.of(context).colorScheme.primary,
                              )
                            : null,
                        title: Text(item.expense.name),
                        subtitle: Text(item.subtitle),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => vm.delete(item.expense.id),
                        ),
                        onTap: () => _openForm(
                          context,
                          ref,
                          existing: item.expense,
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    Expense? existing,
  }) async {
    final l10n = AppLocalizations.of(context);
    final ui = ref.read(expenseListViewModelProvider);
    if (!ui.hasCategories) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.createCategoriesFirst)),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => ExpenseFormView(
        categories: ui.categories,
        existing: existing,
      ),
    );
  }
}
