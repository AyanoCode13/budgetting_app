import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/supported_currencies.dart';
import '../../../domain/supported_locales.dart';
import '../../../l10n/app_localizations.dart';
import '../view_model/settings_view_model.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  static const _systemSentinel = '__system__';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsViewModelProvider);
    final vm = ref.read(settingsViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          ListTile(
            title: Text(l10n.language),
            subtitle: Text(_languageLabel(l10n, settings.languageCode)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final selected = await _pickLanguage(
                context,
                current: settings.languageCode,
              );
              if (selected == null) return;
              await vm.setLanguageCode(
                selected == _systemSentinel ? null : selected,
              );
            },
          ),
          ListTile(
            title: Text(l10n.currency),
            subtitle: Text(_currencyLabel(settings.currencyCode)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final selected = await _pickCurrency(
                context,
                current: settings.currencyCode,
              );
              if (selected != null) {
                await vm.setCurrencyCode(selected);
              }
            },
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${l10n.amount}: ${settings.money(1234.56)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }

  String _languageLabel(AppLocalizations l10n, String? code) {
    if (code == null) return l10n.systemDefault;
    return supportedLanguageOptions
        .firstWhere(
          (o) => o.code == code,
          orElse: () => AppLanguageOption(code: code, nativeName: code),
        )
        .nativeName;
  }

  String _currencyLabel(String code) {
    return supportedCurrencyOptions
        .firstWhere(
          (c) => c.code == code,
          orElse: () => AppCurrencyOption(code: code, label: code),
        )
        .label;
  }

  Future<String?> _pickLanguage(
    BuildContext context, {
    required String? current,
  }) {
    final l10n = AppLocalizations.of(context);
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(title: Text(l10n.language)),
              ...supportedLanguageOptions.map((option) {
                final value = option.code ?? _systemSentinel;
                final selected = option.code == current;
                return ListTile(
                  title: Text(
                    option.code == null
                        ? l10n.systemDefault
                        : option.nativeName,
                  ),
                  trailing: selected ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(context, value),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Future<String?> _pickCurrency(
    BuildContext context, {
    required String current,
  }) {
    final l10n = AppLocalizations.of(context);
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(title: Text(l10n.currency)),
              ...supportedCurrencyOptions.map((option) {
                final selected = option.code == current;
                return ListTile(
                  title: Text(option.label),
                  trailing: selected ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(context, option.code),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
