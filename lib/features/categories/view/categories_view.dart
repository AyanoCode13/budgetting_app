import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../widgets/category_visual.dart';
import '../../../widgets/money_text.dart';
import '../view_model/category_list_view_model.dart';

class CategoriesView extends ConsumerWidget {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(categoryListViewModelProvider);
    final vm = ref.read(categoryListViewModelProvider.notifier);
    final l10n = AppLocalizations.of(context);

    ref.listen(categoryListViewModelProvider, (previous, next) {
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

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categories)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _promptAdd(context, vm),
        child: const Icon(Icons.add),
      ),
      body: ui.nodes.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.errorGeneric(e.toString()))),
        data: (nodes) {
          if (nodes.isEmpty) {
            return Center(child: Text(l10n.noCategoriesYet));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
            itemCount: nodes.length,
            itemBuilder: (context, index) {
              final node = nodes[index];
              final visual = categoryVisualFor(node.name);
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  initiallyExpanded: true,
                  leading: CategoryIconBadge(name: node.name),
                  title: Text(
                    node.name,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: visual.color,
                        ),
                  ),
                  subtitle: node.monthlyBudget == null
                      ? Text(l10n.noBudgetSet)
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (node.monthlyBudget != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: MoneyText(
                            node.monthlyBudget!,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      IconButton(
                        tooltip: l10n.setBudget,
                        icon: const Icon(Icons.account_balance_wallet_outlined),
                        onPressed: () => _promptBudget(context, vm, node),
                      ),
                      IconButton(
                        tooltip: l10n.newSubcategory,
                        icon: const Icon(Icons.add),
                        onPressed: () =>
                            _promptAdd(context, vm, parentId: node.id),
                      ),
                      IconButton(
                        tooltip: l10n.delete,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => vm.delete(node.id),
                      ),
                    ],
                  ),
                  children: [
                    if (node.children.isEmpty)
                      ListTile(
                        dense: true,
                        title: Text(l10n.noSubcategories),
                      )
                    else
                      ...node.children.map(
                        (child) => ListTile(
                          leading: CategoryIconBadge(
                            name: child.name,
                            size: 32,
                          ),
                          title: Text(child.name),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => vm.delete(child.id),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _promptAdd(
    BuildContext context,
    CategoryListViewModel vm, {
    String? parentId,
  }) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(parentId == null ? l10n.newCategory : l10n.newSubcategory),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l10n.name,
            hintText:
                parentId == null ? l10n.categoryHintTop : l10n.categoryHintChild,
          ),
          onSubmitted: (v) => Navigator.pop(context, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(l10n.add),
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty) return;
    await vm.add(name: name, parentId: parentId);
  }

  Future<void> _promptBudget(
    BuildContext context,
    CategoryListViewModel vm,
    CategoryNodeUi node,
  ) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(
      text: node.monthlyBudget?.toStringAsFixed(
            node.monthlyBudget! == node.monthlyBudget!.roundToDouble()
                ? 0
                : 2,
          ) ??
          '',
    );

    final result = await showDialog<_BudgetDialogResult>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.setBudgetTitle(node.name)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.setBudgetHelp),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.monthlyBudget,
                suffixText: l10n.perMonth,
              ),
              onSubmitted: (v) {
                final parsed = double.tryParse(v.trim().replaceAll(',', '.'));
                if (parsed == null || parsed < 0) return;
                Navigator.pop(context, _BudgetDialogResult(parsed));
              },
            ),
          ],
        ),
        actions: [
          if (node.monthlyBudget != null)
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, const _BudgetDialogResult.clear()),
              child: Text(l10n.clearBudget),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final parsed =
                  double.tryParse(controller.text.trim().replaceAll(',', '.'));
              if (parsed == null || parsed < 0) return;
              Navigator.pop(context, _BudgetDialogResult(parsed));
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );

    if (result == null) return;
    await vm.setMonthlyBudget(
      id: node.id,
      monthlyBudget: result.clear ? null : result.amount,
    );
  }
}

class _BudgetDialogResult {
  const _BudgetDialogResult(this.amount) : clear = false;
  const _BudgetDialogResult.clear()
      : amount = null,
        clear = true;

  final double? amount;
  final bool clear;
}
