import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/income_source.dart';
import '../../../l10n/app_localizations.dart';
import '../view_model/income_list_view_model.dart';
import 'income_form_view.dart';

class IncomeView extends ConsumerWidget {
  const IncomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(incomeListViewModelProvider);
    final vm = ref.read(incomeListViewModelProvider.notifier);
    final l10n = AppLocalizations.of(context);

    ref.listen(incomeListViewModelProvider, (previous, next) {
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
      appBar: AppBar(title: Text(l10n.income)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, ref),
        child: const Icon(Icons.add),
      ),
      body: ui.groups.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.errorGeneric(e.toString()))),
        data: (groups) {
          if (groups.isEmpty) {
            return Center(child: Text(l10n.addIncomeHint));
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
                        title: Text(item.source.name),
                        subtitle: Text(item.subtitle),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => vm.delete(item.source.id),
                        ),
                        onTap: () => _openForm(
                          context,
                          ref,
                          existing: item.source,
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
    IncomeSource? existing,
  }) async {
    final l10n = AppLocalizations.of(context);
    final ui = ref.read(incomeListViewModelProvider);
    if (!ui.hasCategories) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.createIncomeCategoriesFirst)),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => IncomeFormView(
        categories: ui.categories,
        existing: existing,
      ),
    );
  }
}
