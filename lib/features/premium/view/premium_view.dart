import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../settings/view_model/settings_view_model.dart';
import '../view_model/premium_view_model.dart';

class PremiumView extends ConsumerWidget {
  const PremiumView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ui = ref.watch(premiumViewModelProvider);
    final vm = ref.read(premiumViewModelProvider.notifier);
    final money = ref.watch(settingsViewModelProvider).money;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.premiumTitle)),
      body: ui.status.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (status) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                status.active ? l10n.premiumActive : l10n.premiumInactive,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(l10n.premiumSubtitle),
              if (ui.message != null) ...[
                const SizedBox(height: 12),
                Text(
                  ui.message == 'missing-function-url'
                      ? l10n.premiumApiMissing
                      : ui.message!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              if (!status.active)
                FilledButton(
                  onPressed: ui.busy ? null : vm.startCheckout,
                  child: Text(l10n.premiumUpgrade),
                )
              else ...[
                FilledButton(
                  onPressed: ui.busy ? null : () => context.push('/premium/banks'),
                  child: Text(l10n.premiumConnectBank),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: ui.busy ? null : vm.sync,
                  child: Text(l10n.premiumSync),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: ui.busy ? null : vm.openPortal,
                  child: Text(l10n.premiumManage),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: ui.busy ? null : vm.refresh,
                  child: Text(l10n.premiumRefresh),
                ),
              ],
              if (ui.pendingConnectionId != null) ...[
                const SizedBox(height: 16),
                FilledButton.tonal(
                  onPressed: ui.busy ? null : vm.finishLinking,
                  child: Text(l10n.premiumFinishLink),
                ),
              ],
              if (status.active) ...[
                const SizedBox(height: 24),
                Text(
                  l10n.premiumAccounts,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (ui.accounts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(l10n.premiumNoAccounts),
                  ),
                ...ui.accounts.map(
                  (account) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(account.name ?? l10n.premiumBankAccount),
                    subtitle: Text(
                      [
                        if (account.ibanLast4 != null) '•••• ${account.ibanLast4}',
                        if (account.currency != null) account.currency!,
                      ].join(' · '),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.premiumInbox,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (ui.inbox.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(l10n.premiumInboxEmpty),
                  ),
                ...ui.inbox.map((tx) {
                  final suggested = ui.categories
                      .where((c) => c.id == tx.suggestedCategoryId)
                      .map((c) => c.name)
                      .firstOrNull;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tx.merchant ?? tx.description ?? l10n.premiumBankTransaction,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            '${tx.bookedOn.toIso8601String().split('T').first} · ${money(tx.amount)}',
                          ),
                          Text(
                            tx.isDebit
                                ? (suggested == null
                                    ? l10n.premiumNeedsCategory
                                    : l10n.premiumSuggestedCategory(suggested))
                                : l10n.premiumCreditPending,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              if (tx.isDebit)
                                FilledButton(
                                  onPressed: ui.busy
                                      ? null
                                      : () => _confirm(context, ref, tx.id),
                                  child: Text(l10n.premiumConfirm),
                                ),
                              TextButton(
                                onPressed: ui.busy ? null : () => vm.ignore(tx),
                                child: Text(l10n.premiumIgnore),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirm(BuildContext context, WidgetRef ref, String txId) async {
    final ui = ref.read(premiumViewModelProvider);
    final tx = ui.inbox.firstWhere((item) => item.id == txId);
    var categoryId = tx.suggestedCategoryId;
    categoryId ??= await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            children: ui.categories
                .map(
                  (category) => ListTile(
                    title: Text(category.name),
                    onTap: () => Navigator.pop(context, category.id),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
    if (categoryId == null) return;
    final selectedCategoryId = categoryId;
    await ref
        .read(premiumViewModelProvider.notifier)
        .confirm(tx, categoryId: selectedCategoryId);
  }
}

class BankConnectView extends ConsumerStatefulWidget {
  const BankConnectView({super.key});

  @override
  ConsumerState<BankConnectView> createState() => _BankConnectViewState();
}

class _BankConnectViewState extends ConsumerState<BankConnectView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(premiumViewModelProvider.notifier).loadInstitutions(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ui = ref.watch(premiumViewModelProvider);
    final vm = ref.read(premiumViewModelProvider.notifier);

    if (!ui.isPremium) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.premiumConnectBank)),
        body: Center(child: Text(l10n.premiumRequired)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.premiumConnectBank)),
      body: ui.institutions.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: ui.institutions.length,
              itemBuilder: (context, index) {
                final bank = ui.institutions[index];
                return ListTile(
                  title: Text(bank.name),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: ui.busy ? null : () => vm.connectInstitution(bank),
                );
              },
            ),
    );
  }
}
