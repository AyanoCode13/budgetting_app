import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/category.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/spend_transaction.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/list_search_field.dart';
import '../../home/view_model/home_view_model.dart';
import '../view_model/spend_list_view_model.dart';
import '../view_model/spend_transactions_controller.dart';
import 'spend_form_view.dart';

class SpendView extends ConsumerWidget {
  const SpendView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(spendListViewModelProvider);
    final vm = ref.read(spendListViewModelProvider.notifier);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoriesModelProvider);
    final expenses = ref.watch(expensesModelProvider);

    ref.listen(spendListViewModelProvider, (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        vm.clearError();
      }

      final undo = next.undoMessage;
      if (undo != null && undo != previous?.undoMessage) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context)
            .showSnackBar(
              SnackBar(
                content: Text(undo),
                action: SnackBarAction(
                  label: l10n.undo,
                  onPressed: () {
                    vm.undoDelete();
                  },
                ),
              ),
            )
            .closed
            .then((reason) {
          if (reason != SnackBarClosedReason.action) {
            vm.clearPendingDeletion();
          }
        });
        vm.clearUndoMessage();
      }
    });

    ref.listen(spendTransactionsControllerProvider, (previous, next) {
      final message = next.syncError;
      if (message != null && message != previous?.syncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.spendSyncFailed(message))),
        );
        ref
            .read(spendTransactionsControllerProvider.notifier)
            .clearSyncError();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.actualSpend),
        actions: [
          IconButton(
            tooltip: l10n.previousMonth,
            onPressed: vm.previousMonth,
            icon: const Icon(Icons.chevron_left),
          ),
          Center(
            child: Text(ui.monthLabel, style: theme.textTheme.titleSmall),
          ),
          IconButton(
            tooltip: l10n.nextMonth,
            onPressed: vm.nextMonth,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final cats = categories.asData?.value;
          final exps = expenses.asData?.value;
          if (cats == null || cats.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.createCategoriesFirst)),
            );
            return;
          }
          _openForm(
            context,
            categories: cats,
            expenses: exps ?? const [],
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: ListSearchField(
              hintText: l10n.searchSpendHint,
              initialQuery: ui.query,
              onChanged: vm.setQuery,
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: vm.refresh,
              child: ui.items.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: [Text(l10n.errorGeneric(e.toString()))],
                ),
                data: (items) {
                  if (items.isEmpty) {
                    final emptyMessage = ui.query.trim().isEmpty
                        ? l10n.logSpendHint
                        : l10n.noSearchResults;
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      children: [
                        const SizedBox(height: 48),
                        Center(child: Text(emptyMessage)),
                      ],
                    );
                  }
                  return ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return ListTile(
                        leading: Icon(
                          item.isPending
                              ? Icons.cloud_upload_outlined
                              : (item.transaction.receiptPath != null
                                  ? Icons.receipt_outlined
                                  : Icons.receipt_long_outlined),
                          color: item.isPending
                              ? theme.colorScheme.tertiary
                              : null,
                        ),
                        title: Text(item.title),
                        subtitle: Text(
                          item.isPending
                              ? '${item.subtitle} · ${l10n.spendPending}'
                              : item.subtitle,
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () =>
                              vm.delete(item.transaction.id),
                        ),
                        onTap: () {
                          if (item.isPending) return;
                          final cats = categories.asData?.value;
                          final exps = expenses.asData?.value;
                          if (cats == null) return;
                          _openForm(
                            context,
                            categories: cats,
                            expenses: exps ?? const [],
                            existing: item.transaction,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openForm(
    BuildContext context, {
    required List<BudgetCategory> categories,
    required List<Expense> expenses,
    SpendTransaction? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SpendFormView(
        categories: categories,
        expenses: expenses,
        existing: existing,
      ),
    );
  }
}
