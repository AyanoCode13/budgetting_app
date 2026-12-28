import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/expense.dart';
import '../../../domain/reminder_math.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/category_visual.dart';
import '../../../widgets/list_search_field.dart';
import '../../../widgets/money_text.dart';
import '../../../widgets/undo_snack_bar.dart';
import '../../spend/view/show_log_spend_sheet.dart';
import '../../spend/view_model/spend_transactions_controller.dart';
import '../view_model/expense_list_view_model.dart';
import 'expense_form_view.dart';

class ExpensesView extends ConsumerWidget {
  const ExpensesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(expenseListViewModelProvider);
    final vm = ref.read(expenseListViewModelProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final expenseColor = theme.colorScheme.error;

    ref.listen(expenseListViewModelProvider, (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
        vm.clearError();
      }

      final undo = next.undoMessage;
      if (undo != null && undo != previous?.undoMessage) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context)
            .showSnackBar(
              undoSnackBar(
                message: undo,
                undoLabel: l10n.undo,
                onUndo: vm.undoDelete,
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

    final byId = {for (final c in ui.categories) c.id: c};

    return Scaffold(
      appBar: AppBar(title: Text(l10n.expenses)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, ref),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: ListSearchField(
              hintText: l10n.searchExpensesHint,
              initialQuery: ui.query,
              onChanged: vm.setQuery,
            ),
          ),
          Expanded(
            child: ui.groups.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) =>
                  Center(child: Text(l10n.errorGeneric(e.toString()))),
              data: (groups) {
                if (groups.isEmpty) {
                  final emptyMessage = ui.query.trim().isEmpty
                      ? l10n.addExpenseHint
                      : l10n.noSearchResults;
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 48,
                            color: theme.colorScheme.outline,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            emptyMessage,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 88),
                  itemCount: groups.length,
                  itemBuilder: (context, index) {
                    final group = groups[index];
                    final groupCat = ui.categories
                        .where((c) => c.isTopLevel && c.name == group.title)
                        .firstOrNull;
                    final groupVisual = categoryVisualFor(
                      group.title,
                      iconKey: groupCat?.iconKey,
                    );
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ExpansionTile(
                        initiallyExpanded: true,
                        leading: CategoryIconBadge(
                          name: group.title,
                          iconKey: groupCat?.iconKey,
                        ),
                        title: Text(
                          group.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: groupVisual.color,
                          ),
                        ),
                        children: group.items.map((item) {
                          final cat = byId[item.expense.categoryId];
                          final leafName = cat?.name ?? group.title;
                          return ListTile(
                            leading: CategoryIconBadge(
                              name: leafName,
                              iconKey: cat?.iconKey,
                              size: 36,
                            ),
                            title: Row(
                              children: [
                                Expanded(child: Text(item.expense.name)),
                                MoneyText(
                                  item.expense.amount,
                                  style: theme.textTheme.titleSmall,
                                  color: expenseColor,
                                ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.subtitle),
                                if (item.goalLabel != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    item.goalLabel!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                                if (item.progressLabel != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    item.progressLabel!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                                if (item.progressRatio != null) ...[
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: item.progressRatio!.clamp(
                                        0.0,
                                        1.0,
                                      ),
                                      minHeight: 6,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (item.expense.timeSensitive)
                                  IconButton(
                                    tooltip: l10n.markAsPaid,
                                    icon: Icon(
                                      Icons.check_circle_outline,
                                      color: theme.colorScheme.primary,
                                    ),
                                    onPressed: () async {
                                      final due = nextDueDate(
                                        item.expense,
                                        DateTime.now(),
                                      );
                                      if (due == null) return;
                                      await ref
                                          .read(
                                            spendTransactionsControllerProvider
                                                .notifier,
                                          )
                                          .markExpensePaid(item.expense, due);
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            l10n.markedAsPaid(
                                              item.expense.name,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                IconButton(
                                  tooltip: l10n.logSpend,
                                  icon: const Icon(Icons.receipt_long_outlined),
                                  onPressed: () => showLogSpendSheet(
                                    context,
                                    ref,
                                    linkedExpense: item.expense,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => vm.delete(item.expense.id),
                                ),
                              ],
                            ),
                            onTap: () =>
                                _openForm(context, ref, existing: item.expense),
                          );
                        }).toList(),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    Expense? existing,
  }) async {
    final ui = ref.read(expenseListViewModelProvider);
    await showExpenseFormDialog(
      context,
      categories: ui.categories,
      existing: existing,
    );
  }
}
