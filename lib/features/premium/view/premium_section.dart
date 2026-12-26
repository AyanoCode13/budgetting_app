import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../view_model/premium_view_model.dart';
import 'premium_messages.dart';

class PremiumSection extends ConsumerWidget {
  const PremiumSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ui = ref.watch(premiumViewModelProvider);
    final vm = ref.read(premiumViewModelProvider.notifier);

    ref.listen(premiumViewModelProvider, (previous, next) {
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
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

    final until = ui.entitlement.premiumUntil;
    final statusLabel = ui.isLoading
        ? l10n.premiumChecking
        : ui.isPremium
            ? (until == null
                ? l10n.premiumActive
                : l10n.premiumUntil(_formatDate(until)))
            : l10n.premiumFree;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: Icon(
            ui.isPremium ? Icons.workspace_premium : Icons.workspace_premium_outlined,
            color: ui.isPremium ? theme.colorScheme.primary : null,
          ),
          title: Text(l10n.premium),
          subtitle: Text(statusLabel),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (!ui.isPremium)
                FilledButton(
                  onPressed: ui.isBusy ? null : vm.startCheckout,
                  child: Text(l10n.upgradeToPremium),
                ),
              if (ui.isPremium)
                OutlinedButton(
                  onPressed: ui.isBusy ? null : vm.openBillingPortal,
                  child: Text(l10n.manageSubscription),
                ),
              TextButton(
                onPressed: ui.isBusy
                    ? null
                    : () async {
                        await vm.refreshEntitlement();
                        if (!context.mounted) return;
                        final latest = ref.read(premiumViewModelProvider);
                        if (latest.errorMessage == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.entitlementRefreshed)),
                          );
                        }
                      },
                child: Text(l10n.refreshEntitlement),
              ),
            ],
          ),
        ),
        ListTile(
          leading: const Icon(Icons.account_balance_outlined),
          title: Text(l10n.bankSync),
          subtitle: Text(
            ui.isPremium ? l10n.bankSyncSubtitle : l10n.premiumRequiredForBank,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/banks'),
        ),
      ],
    );
  }

  static String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }
}
