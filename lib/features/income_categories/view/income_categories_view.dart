import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../view_model/income_category_list_view_model.dart';

class IncomeCategoriesView extends ConsumerWidget {
  const IncomeCategoriesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(incomeCategoryListViewModelProvider);
    final vm = ref.read(incomeCategoryListViewModelProvider.notifier);
    final l10n = AppLocalizations.of(context);

    ref.listen(incomeCategoryListViewModelProvider, (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        vm.clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.incomeCategories)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _promptAdd(context, vm),
        child: const Icon(Icons.add),
      ),
      body: ui.items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.errorGeneric(e.toString()))),
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Text(l10n.noIncomeCategoriesYet));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text(item.name),
                trailing: IconButton(
                  tooltip: l10n.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(l10n.deleteIncomeCategoryTitle),
                        content: Text(l10n.deleteIncomeCategoryBody(item.name)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text(l10n.cancel),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: Text(l10n.delete),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) await vm.delete(item.id);
                  },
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
    IncomeCategoryListViewModel vm,
  ) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.newIncomeCategory),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l10n.name,
            hintText: l10n.incomeCategoryHint,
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
    await vm.add(name);
  }
}
