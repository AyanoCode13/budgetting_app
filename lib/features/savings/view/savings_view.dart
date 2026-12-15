import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/saving_goal.dart';
import '../../../l10n/app_localizations.dart';
import '../view_model/saving_goal_list_view_model.dart';
import 'saving_goal_form_view.dart';

class SavingsView extends ConsumerWidget {
  const SavingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(savingGoalListViewModelProvider);
    final vm = ref.read(savingGoalListViewModelProvider.notifier);
    final l10n = AppLocalizations.of(context);

    ref.listen(savingGoalListViewModelProvider, (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        vm.clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.savings)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: ui.items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.errorGeneric(e.toString()))),
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Text(l10n.addSavingGoalHint));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                leading: const Icon(Icons.savings_outlined),
                title: Text(item.goal.name),
                subtitle: Text(item.subtitle),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => vm.delete(item.goal.id),
                ),
                onTap: () => _openForm(context, existing: item.goal),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openForm(
    BuildContext context, {
    SavingGoal? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SavingGoalFormView(existing: existing),
    );
  }
}