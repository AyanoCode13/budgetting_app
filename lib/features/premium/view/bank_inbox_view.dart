import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/bank_transaction.dart';
import '../../../domain/models/category.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/category_dropdown_field.dart';
import '../../home/view_model/home_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';
import '../view_model/bank_view_model.dart';
import '../view_model/premium_view_model.dart';
import 'premium_bank_gate.dart';
import 'premium_messages.dart';

class BankInboxView extends ConsumerWidget {
  const BankInboxView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final premium = ref.watch(premiumViewModelProvider);
    final ui = ref.watch(bankViewModelProvider);
    final vm = ref.read(bankViewModelProvider.notifier);
    final categories = ref.watch(categoriesModelProvider).asData?.value ??
        const <BudgetCategory>[];

    ref.listen(bankViewModelProvider, (previous, next) {
      final error = next.errorMessage;
      if (error != null && error != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizePremiumMessage(l10n, error))),
        );
        vm.clearMessages();
      }
      final info = next.infoMessage;
      if (info != null && info != previous?.infoMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizePremiumMessage(l10n, info))),
        );
        vm.clearMessages();
      }
    });

    if (premium.isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.reviewInbox)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (!premium.isPremium) {
      return PremiumBankGate(title: l10n.reviewInbox);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reviewInbox)),
      body: RefreshIndicator(
        onRefresh: vm.refresh,
        child: ui.isLoading && ui.inbox.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  Center(child: CircularProgressIndicator()),
                ],
              )
            : ui.inbox.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    children: [
                      const SizedBox(height: 48),
                      Center(child: Text(l10n.inboxEmpty)),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: ui.inbox.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _InboxReviewCard(
                        transaction: ui.inbox[index],
                        categories: categories,
                      );
                    },
                  ),
      ),
    );
  }
}

class _InboxReviewCard extends ConsumerWidget {
  const _InboxReviewCard({
    required this.transaction,
    required this.categories,
  });

  final BankInboxTransaction transaction;
  final List<BudgetCategory> categories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ui = ref.watch(bankViewModelProvider);
    final vm = ref.read(bankViewModelProvider.notifier);
    final settings = ref.watch(settingsViewModelProvider);
    final selectedId = vm.categoryFor(transaction);
    final dateLabel =
        '${transaction.bookedOn.year.toString().padLeft(4, '0')}-'
        '${transaction.bookedOn.month.toString().padLeft(2, '0')}-'
        '${transaction.bookedOn.day.toString().padLeft(2, '0')}';
    final merchant = transaction.merchant.isEmpty
        ? l10n.spendEntry
        : transaction.merchant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(merchant, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              '$dateLabel · ${settings.money(transaction.displayAmount)}'
              '${transaction.currency.isEmpty ? '' : ' ${transaction.currency}'}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            if (transaction.isCredit)
              Text(
                l10n.bankCreditStaysInInbox,
                style: theme.textTheme.bodySmall,
              )
            else ...[
              Text(
                selectedId == null
                    ? l10n.noSuggestedCategory
                    : l10n.suggestedCategory,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              CategoryDropdownField(
                key: ValueKey('${transaction.id}-$selectedId'),
                labelText: l10n.changeCategory,
                options: [
                  for (final category in categories)
                    CategoryDropdownOption(
                      id: category.id,
                      label: category.name,
                    ),
                ],
                value: selectedId,
                onChanged: (id) => vm.selectCategory(transaction.id, id),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (transaction.isDebit)
                  FilledButton(
                    onPressed: ui.isBusy ? null : () => vm.confirm(transaction),
                    child: Text(l10n.confirmTransaction),
                  ),
                TextButton(
                  onPressed: ui.isBusy ? null : () => vm.ignore(transaction),
                  child: Text(l10n.ignoreTransaction),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
