import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../view_model/premium_view_model.dart';

class PremiumBankGate extends ConsumerWidget {
  const PremiumBankGate({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final premium = ref.watch(premiumViewModelProvider);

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
