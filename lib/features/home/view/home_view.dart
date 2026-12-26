import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/budget_summary.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/money_text.dart';
import '../../settings/view_model/settings_view_model.dart';
import '../../spend/view/show_log_spend_sheet.dart';
import '../../spend/view_model/spend_transactions_controller.dart';
import '../view_model/home_view_model.dart';
import 'home_charts.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(homeViewModelProvider);
    final vm = ref.read(homeViewModelProvider.notifier);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.thisMonth),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showLogSpendSheet(context, ref),
        icon: const Icon(Icons.receipt_long_outlined),
        label: Text(l10n.logSpend),
      ),
      body: RefreshIndicator(
        onRefresh: vm.refresh,
        child: ui.summary.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            children: [Text(l10n.couldNotLoadBudget(e.toString()))],
          ),
          data: (summary) {
            final remainingColor = summary.remaining >= 0
                ? theme.colorScheme.primary
                : theme.colorScheme.error;

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 88),
              children: [
                Text(
                  l10n.leftToSpend,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                MoneyText(
                  summary.remaining,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  color: remainingColor,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        label: l10n.income,
                        amount: summary.totalIncome,
                        onTap: () => context.go('/income'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatTile(
                        label: l10n.plannedExpenses,
                        amount: summary.totalExpenses,
                        onTap: () => context.go('/expenses'),
                      ),
                    ),
                  ],
                ),
                if (summary.totalSavings > 0) ...[
                  const SizedBox(height: 12),
                  _StatTile(
                    label: l10n.savingsPlanned,
                    amount: summary.totalSavings,
                  ),
                ],
                const SizedBox(height: 28),
                Text(
                  l10n.actualVsPlanned,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.actualVsPlannedSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        label: l10n.actualSpend,
                        amount: summary.totalActualExpenses,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatTile(
                        label: l10n.spendVariance,
                        amount: summary.spendVariance,
                        emphasizeNegative: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _StatTile(
                  label: l10n.actualRemaining,
                  amount: summary.actualRemaining,
                  emphasizeNegative: true,
                ),
                if (ui.dueSoon.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Text(
                    l10n.dueSoon,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...ui.dueSoon.map((item) {
                    final dueLabel =
                        '${item.dueDate.year}-'
                        '${item.dueDate.month.toString().padLeft(2, '0')}-'
                        '${item.dueDate.day.toString().padLeft(2, '0')}';
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.notifications_active_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(item.expense.name),
                      subtitle: Text(
                        item.daysUntilDue == 0
                            ? l10n.dueToday
                            : l10n.dueInDays(item.daysUntilDue, dueLabel),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          MoneyText(item.expense.amount),
                          IconButton(
                            tooltip: l10n.markAsPaid,
                            icon: const Icon(Icons.check_circle_outline),
                            onPressed: () async {
                              await ref
                                  .read(
                                    spendTransactionsControllerProvider
                                        .notifier,
                                  )
                                  .markExpensePaid(
                                    item.expense,
                                    item.dueDate,
                                  );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    l10n.markedAsPaid(item.expense.name),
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
                        ],
                      ),
                    );
                  }),
                ],
                const SizedBox(height: 28),
                SpendTrendChart(points: ui.spendTrend),
                if (summary.categoryBreakdown
                    .any((c) => c.amount > 0 || c.actualAmount > 0)) ...[
                  const SizedBox(height: 28),
                  CategoryBreakdownChart(summary: summary),
                ],
                const SizedBox(height: 28),
                Text(
                  l10n.byCategory,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                if (summary.categoryBreakdown.isEmpty)
                  Text(
                    l10n.noExpensesThisMonth,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  ...summary.categoryBreakdown.map(
                    (item) => _CategoryBudgetRow(item: item),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CategoryBudgetRow extends ConsumerWidget {
  const _CategoryBudgetRow({required this.item});

  final CategoryBreakdown item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsViewModelProvider);
    final money = settings.money;

    final tracked = settings.budgetRolloverUsesActuals
        ? item.actualAmount
        : item.amount;
    final progress = item.hasBudget && item.budget! > 0
        ? (tracked / item.budget!).clamp(0.0, 1.5)
        : (tracked <= 0 && item.amount <= 0 ? 0.0 : null);

    final overBudget =
        item.hasBudget && item.remaining != null && item.remaining! < 0;
    final barColor =
        overBudget ? theme.colorScheme.error : theme.colorScheme.primary;

    final budgetLabel = item.hasBudget
        ? (item.rollover > 0
            ? l10n.budgetWithRollover(
                money(item.budget!),
                money(item.rollover),
              )
            : l10n.budgetCap(money(item.budget!)))
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              MoneyText(item.amount),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            l10n.plannedVsActual(
              money(item.amount),
              money(item.actualAmount),
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (item.hasBudget) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    budgetLabel!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  overBudget
                      ? l10n.overBudget(money(item.remaining!.abs()))
                      : l10n.budgetRemaining(money(item.remaining!)),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: overBudget
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              l10n.categorySpendResetsMonthly,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: progress == null
                ? LinearProgressIndicator(
                    value: 0,
                    minHeight: 8,
                    backgroundColor:
                        theme.colorScheme.surfaceContainerHighest,
                  )
                : LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 8,
                    color: barColor,
                    backgroundColor:
                        theme.colorScheme.surfaceContainerHighest,
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.amount,
    this.emphasizeNegative = false,
    this.onTap,
  });

  final String label;
  final double amount;
  final bool emphasizeNegative;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = emphasizeNegative && amount < 0
        ? theme.colorScheme.error
        : null;
    final content = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          MoneyText(
            amount,
            style: theme.textTheme.titleLarge,
            color: color,
          ),
        ],
      ),
    );
    return Material(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(12),
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: content,
            ),
    );
  }
}
