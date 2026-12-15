import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/saving_contribution.dart';
import '../../../domain/models/saving_goal.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/money_text.dart';
import '../view_model/saving_goal_list_view_model.dart';
import 'saving_contribution_form_view.dart';
import 'saving_goal_form_view.dart';

class SavingsView extends ConsumerWidget {
  const SavingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(savingGoalListViewModelProvider);
    final vm = ref.read(savingGoalListViewModelProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    ref.listen(savingGoalListViewModelProvider, (previous, next) {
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
      appBar: AppBar(title: Text(l10n.savings)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openGoalForm(context),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: vm.refresh,
        child: ui.items.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            children: [Text(l10n.errorGeneric(e.toString()))],
          ),
          data: (items) {
            if (items.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 48),
                  Center(child: Text(l10n.addSavingGoalHint)),
                ],
              );
            }
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
              itemCount: items.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                final ratio = item.progressRatio;
                final complete = ratio != null && ratio >= 1;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          complete
                              ? Icons.check_circle_outline
                              : Icons.savings_outlined,
                          color: complete ? theme.colorScheme.primary : null,
                        ),
                        title: Text(item.goal.name),
                        subtitle: Text(item.subtitle),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: l10n.logContribution,
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => _openContributionForm(
                                context,
                                goal: item.goal,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => vm.delete(item.goal.id),
                            ),
                          ],
                        ),
                        onTap: () =>
                            _openGoalForm(context, existing: item.goal),
                      ),
                      if (item.progressLabel != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          item.progressLabel!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (ratio != null) ...[
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: ratio.clamp(0.0, 1.0),
                            minHeight: 8,
                            color: complete
                                ? theme.colorScheme.primary
                                : theme.colorScheme.tertiary,
                            backgroundColor:
                                theme.colorScheme.surfaceContainerHighest,
                          ),
                        ),
                      ],
                      if (item.contributions.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        ...item.contributions.take(5).map((c) {
                          final date =
                              '${c.contributedOn.year}-'
                              '${c.contributedOn.month.toString().padLeft(2, '0')}-'
                              '${c.contributedOn.day.toString().padLeft(2, '0')}';
                          final note = c.notes?.trim();
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.north_east, size: 18),
                            title: Text(
                              note == null || note.isEmpty
                                  ? date
                                  : '$date · $note',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                MoneyText(c.amount),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 18),
                                  onPressed: () =>
                                      vm.deleteContribution(c.id),
                                ),
                              ],
                            ),
                            onTap: () => _openContributionForm(
                              context,
                              goal: item.goal,
                              existing: c,
                            ),
                          );
                        }),
                        if (item.contributions.length > 5)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              l10n.savingMoreContributions(
                                item.contributions.length - 5,
                              ),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ] else
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            l10n.logContributionHint,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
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
      ),
    );
  }

  Future<void> _openGoalForm(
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

  Future<void> _openContributionForm(
    BuildContext context, {
    required SavingGoal goal,
    SavingContribution? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SavingContributionFormView(
        goal: goal,
        existing: existing,
      ),
    );
  }
}
