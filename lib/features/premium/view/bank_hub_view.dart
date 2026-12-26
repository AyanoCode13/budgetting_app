import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../view_model/bank_view_model.dart';
import '../view_model/premium_view_model.dart';
import 'premium_bank_gate.dart';
import 'premium_messages.dart';

class BankHubView extends ConsumerStatefulWidget {
  const BankHubView({super.key});

  @override
  ConsumerState<BankHubView> createState() => _BankHubViewState();
}

class _BankHubViewState extends ConsumerState<BankHubView>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(premiumViewModelProvider.notifier).refreshEntitlement();
      ref.read(bankViewModelProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(premiumViewModelProvider.notifier).refreshEntitlement();
      ref.read(bankViewModelProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final premium = ref.watch(premiumViewModelProvider);
    final ui = ref.watch(bankViewModelProvider);
    final vm = ref.read(bankViewModelProvider.notifier);

    ref.listen(premiumViewModelProvider, (previous, next) {
      if (next.isPremium && previous?.isPremium != true) {
        vm.refresh();
      }
    });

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
        appBar: AppBar(title: Text(l10n.bankSync)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (!premium.isPremium) {
      return PremiumBankGate(title: l10n.bankSync);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bankSync),
        actions: [
          IconButton(
            tooltip: l10n.syncBank,
            onPressed: ui.isBusy ? null : vm.sync,
            icon: const Icon(Icons.sync),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/banks/connect'),
        icon: const Icon(Icons.add),
        label: Text(l10n.connectBank),
      ),
      body: RefreshIndicator(
        onRefresh: vm.refresh,
        child: ui.isLoading && ui.accounts.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  Center(child: CircularProgressIndicator()),
                ],
              )
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.inbox_outlined),
                    title: Text(l10n.reviewInbox),
                    subtitle: Text(l10n.reviewInboxCount(ui.inbox.length)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/banks/inbox'),
                  ),
                  const Divider(),
                  Text(
                    l10n.linkedAccounts,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (ui.accounts.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(l10n.noLinkedAccounts),
                    )
                  else
                    ...ui.accounts.map((account) {
                      String? connectionName;
                      for (final connection in ui.connections) {
                        if (connection.id == account.connectionId) {
                          connectionName = connection.institutionName;
                          break;
                        }
                      }
                      final bits = <String>[
                        if (connectionName != null && connectionName.isNotEmpty)
                          connectionName,
                        if (account.iban != null) account.iban!,
                        if (account.currency != null) account.currency!,
                      ];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.account_balance_wallet_outlined),
                        title: Text(
                          account.name.isEmpty ? l10n.bankAccount : account.name,
                        ),
                        subtitle: bits.isEmpty ? null : Text(bits.join(' · ')),
                      );
                    }),
                  if (ui.connections.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    ...ui.connections.map((connection) {
                      final expiry = connection.consentExpiresAt;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          connection.institutionName.isEmpty
                              ? l10n.bankAccount
                              : connection.institutionName,
                        ),
                        subtitle: Text(
                          [
                            if (connection.status.isNotEmpty) connection.status,
                            if (expiry != null)
                              l10n.consentExpires(_formatDate(expiry)),
                          ].join(' · '),
                        ),
                      );
                    }),
                  ],
                ],
              ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }
}
