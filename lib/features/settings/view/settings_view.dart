import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/notifications/reminder_scheduler.dart';
import '../../../domain/backup/backup_bundle.dart';
import '../../../domain/supported_currencies.dart';
import '../../../domain/supported_locales.dart';
import '../../../l10n/app_localizations.dart';
import '../../backup/view_model/backup_view_model.dart';
import '../../export/view/export_csv_sheet.dart';
import '../../lock/view/app_lock_setup_sheet.dart';
import '../../lock/view_model/app_lock_view_model.dart';
import '../view_model/settings_view_model.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  static const _systemSentinel = '__system__';
  static const privacyPolicyUrl =
      'https://ayanocode13.github.io/budgetting_app/privacy.html';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsViewModelProvider);
    final vm = ref.read(settingsViewModelProvider.notifier);
    final appLock = ref.watch(appLockViewModelProvider);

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
          ListTile(
            title: Text(l10n.theme),
            subtitle: Text(_themeLabel(l10n, settings.themeMode)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final selected = await _pickTheme(
                context,
                current: settings.themeMode,
              );
              if (selected != null) {
                await vm.setThemeMode(selected);
              }
            },
          ),
          SwitchListTile(
            title: Text(l10n.budgetRolloverUsesActuals),
            subtitle: Text(l10n.budgetRolloverUsesActualsHelp),
            value: settings.budgetRolloverUsesActuals,
            onChanged: (value) => vm.setBudgetRolloverUsesActuals(value),
          ),
          ListTile(
            title: Text(l10n.appLockTitle),
            subtitle: Text(
              appLock.enabled
                  ? l10n.appLockEnabled
                  : l10n.appLockSettingsHelp,
            ),
            trailing: const Icon(Icons.lock_outline),
            onTap: () => showAppLockSetupSheet(context, ref),
          ),
          ListTile(
            title: Text(l10n.exportCsv),
            subtitle: Text(l10n.exportCsvSubtitle),
            trailing: const Icon(Icons.download_outlined),
            onTap: () => showExportCsvSheet(context),
          ),
          ListTile(
            title: Text(l10n.backupData),
            subtitle: Text(l10n.backupDataSubtitle),
            trailing: const Icon(Icons.backup_outlined),
            onTap: () => _runBackup(context, ref),
          ),
          ListTile(
            title: Text(l10n.restoreData),
            subtitle: Text(l10n.restoreDataSubtitle),
            trailing: const Icon(Icons.restore_outlined),
            onTap: () => _runRestore(context, ref),
          ),
          const Divider(),
          ListTile(
            title: Text(l10n.allowNotifications),
            subtitle: Text(l10n.allowNotificationsHelp),
            trailing: const Icon(Icons.notifications_outlined),
            onTap: () async {
              final scheduler = ref.read(reminderSchedulerProvider);
              if (!scheduler.supportsScheduling) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.notificationsUnsupported)),
                );
                return;
              }
              final granted = await scheduler.requestPermission();
              if (!context.mounted) return;
              if (granted) {
                await scheduler.rescheduleAll();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.notificationsEnabled)),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.notificationsDenied)),
                );
              }
            },
          ),
          const Divider(),
          ListTile(
            title: Text(l10n.privacyPolicy),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => _openPrivacyPolicy(context),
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

  Future<void> _openPrivacyPolicy(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    try {
      final launched = await launchUrl(
        Uri.parse(privacyPolicyUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorGeneric(privacyPolicyUrl))),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric(e.toString()))),
      );
    }
  }

  Future<void> _runBackup(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final backupVm = ref.read(backupViewModelProvider.notifier);
    await backupVm.backup();
    if (!context.mounted) return;
    final state = ref.read(backupViewModelProvider);
    final message = state.message;
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      backupVm.clearMessage();
    } else if (state.isBusy) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.backupInProgress)),
      );
    }
  }

  Future<void> _runRestore(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final backupVm = ref.read(backupViewModelProvider.notifier);
    try {
      final bundle = await backupVm.pickBackupFile();
      if (bundle == null || !context.mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.restoreData),
          content: Text(l10n.restoreConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.restoreData),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;

      await backupVm.restoreBundle(bundle);
      if (!context.mounted) return;
      final state = ref.read(backupViewModelProvider);
      final message = state.message;
      if (message != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        backupVm.clearMessage();
      }
    } on BackupFormatException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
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

  String _themeLabel(AppLocalizations l10n, ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => l10n.themeLight,
      ThemeMode.dark => l10n.themeDark,
      ThemeMode.system => l10n.themeSystem,
    };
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

  Future<ThemeMode?> _pickTheme(
    BuildContext context, {
    required ThemeMode current,
  }) {
    final l10n = AppLocalizations.of(context);
    const options = [
      ThemeMode.system,
      ThemeMode.light,
      ThemeMode.dark,
    ];
    return showModalBottomSheet<ThemeMode>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(title: Text(l10n.theme)),
              ...options.map((mode) {
                final selected = mode == current;
                return ListTile(
                  title: Text(_themeLabel(l10n, mode)),
                  trailing: selected ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(context, mode),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
