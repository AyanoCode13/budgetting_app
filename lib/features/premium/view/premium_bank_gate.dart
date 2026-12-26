import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../view_model/premium_view_model.dart';
import 'premium_messages.dart';

class PremiumBankGate extends ConsumerWidget {
  const PremiumBankGate({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final premium = ref.watch(premiumViewModelProvider);

    ref.listen(premiumViewModelProvider, (previous, next) {
      final error = next.errorMessage;
      if (error != null && error != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizePremiumMessage(l10n, error))),
        );
        ref.read(premiumViewModelProvider.notifier).clearMessages();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/profile');
            }
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.premiumRequiredForBank),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: premium.isBusy
                  ? null
                  : () =>
                      ref.read(premiumViewModelProvider.notifier).startCheckout(),
              child: Text(l10n.upgradeToPremium),
            ),
          ],
        ),
      ),
    );
  }
}
