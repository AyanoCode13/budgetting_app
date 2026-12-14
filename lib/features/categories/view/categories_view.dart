import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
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
              return ExpansionTile(
                initiallyExpanded: true,
                title: Text(node.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: l10n.newSubcategory,
                      icon: const Icon(Icons.add),
                      onPressed: () =>
                          _promptAdd(context, vm, parentId: node.id),
                    ),
                    IconButton(
                      tooltip: l10n.delete,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final confirmed =
                            await _confirmDelete(context, node.name);
                        if (confirmed == true) await vm.delete(node.id);
                      },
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
                        title: Text(child.name),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final confirmed =
                                await _confirmDelete(context, child.name);
                            if (confirmed == true) {
                              await vm.delete(child.id);
                            }
                          },
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, String name) {
    final l10n = AppLocalizations.of(context);
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteCategoryTitle),
        content: Text(l10n.deleteCategoryBody(name)),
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
}
