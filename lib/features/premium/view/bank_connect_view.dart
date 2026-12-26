import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../view_model/bank_view_model.dart';
import '../view_model/premium_view_model.dart';
import 'premium_bank_gate.dart';
import 'premium_messages.dart';

const _bankCountries = ['RO', 'DE', 'FR', 'AT', 'BE', 'NL', 'IT', 'ES', 'PL'];

class BankConnectView extends ConsumerStatefulWidget {
  const BankConnectView({super.key});

  @override
  ConsumerState<BankConnectView> createState() => _BankConnectViewState();
}

class _BankConnectViewState extends ConsumerState<BankConnectView>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(premiumViewModelProvider).isPremium) {
        ref.read(bankViewModelProvider.notifier).loadInstitutions();
      }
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
        vm.loadInstitutions();
      }
    });

    ref.listen(bankViewModelProvider, (previous, next) {
      if (!premium.isPremium) return;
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
        appBar: AppBar(title: Text(l10n.connectBank)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (!premium.isPremium) {
      return PremiumBankGate(title: l10n.connectBank);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.connectBank)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: DropdownButtonFormField<String>(
              initialValue: ui.country,
              decoration: InputDecoration(labelText: l10n.bankCountry),
              items: [
                for (final country in _bankCountries)
                  DropdownMenuItem(value: country, child: Text(country)),
              ],
              onChanged: ui.isBusy
                  ? null
                  : (value) {
                      if (value == null) return;
                      vm.loadInstitutions(country: value);
                    },
            ),
          ),
          Expanded(
            child: ui.isBusy && ui.institutions.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ui.institutions.isEmpty
                ? Center(child: Text(l10n.noInstitutions))
                : ListView.separated(
                    itemCount: ui.institutions.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final institution = ui.institutions[index];
                      return ListTile(
                        leading: const Icon(Icons.account_balance_outlined),
                        title: Text(institution.name),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: ui.isBusy
                            ? null
                            : () => vm.connectInstitution(institution),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
