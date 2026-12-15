import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../auth/view_model/auth_view_model.dart';

class MoreView extends ConsumerWidget {
  const MoreView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authViewModelProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.more)),
      body: ListView(
        children: [
          if (user != null)
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(user.name?.isNotEmpty == true ? user.name! : user.email),
              subtitle: Text(user.email),
            ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: Text(l10n.categories),
            subtitle: Text(l10n.categoriesSubtitle),
            onTap: () => context.push('/categories'),
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: Text(l10n.incomeCategories),
            subtitle: Text(l10n.incomeCategoriesSubtitle),
            onTap: () => context.push('/income-categories'),
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: Text(l10n.actualSpend),
            subtitle: Text(l10n.actualSpendSubtitle),
            onTap: () => context.push('/spend'),
          ),
          ListTile(
            leading: const Icon(Icons.savings_outlined),
            title: Text(l10n.savings),
            subtitle: Text(l10n.savingsSubtitle),
            onTap: () => context.push('/savings'),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(l10n.settings),
            subtitle: Text(l10n.settingsSubtitle),
            onTap: () => context.push('/settings'),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l10n.signOut),
            onTap: () => ref.read(authViewModelProvider.notifier).signOut(),
          ),
        ],
      ),
    );
  }
}
