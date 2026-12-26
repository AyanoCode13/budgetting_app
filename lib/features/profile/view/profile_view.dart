import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../di/providers.dart';
import '../../../domain/supported_currencies.dart';
import '../../../domain/supported_locales.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/view_model/auth_view_model.dart';
import '../../premium/view/premium_section.dart';
import '../../settings/view_model/settings_view_model.dart';

final profileAvatarFileProvider = FutureProvider<File?>((ref) async {
  return ref.watch(avatarStoreProvider).currentFile();
});

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  static const _systemSentinel = '__system__';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final user = ref.watch(authViewModelProvider).asData?.value;
    final settings = ref.watch(settingsViewModelProvider);
    final settingsVm = ref.read(settingsViewModelProvider.notifier);
    final avatarAsync = ref.watch(profileAvatarFileProvider);

    final displayName =
        user?.name?.isNotEmpty == true ? user!.name! : (user?.email ?? '');

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const SizedBox(height: 8),
          Center(
            child: Column(
              children: [
                Tooltip(
                  message: l10n.changePhoto,
                  child: InkWell(
                    onTap: () => _pickAvatar(context, ref),
                    customBorder: const CircleBorder(),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: theme.colorScheme.primaryContainer,
                          foregroundImage: avatarAsync.maybeWhen(
                            data: (file) =>
                                file == null ? null : FileImage(file),
                            orElse: () => null,
                          ),
                          child: avatarAsync.maybeWhen(
                            data: (file) => file != null
                                ? null
                                : Icon(
                                    Icons.person,
                                    size: 48,
                                    color: theme.colorScheme.onPrimaryContainer,
                                  ),
                            orElse: () => Icon(
                              Icons.person,
                              size: 48,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Material(
                            color: theme.colorScheme.primary,
                            shape: const CircleBorder(),
                            elevation: 1,
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Icon(
                                Icons.edit_outlined,
                                size: 16,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  displayName,
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                if (user?.email != null && user?.name?.isNotEmpty == true)
                  Text(
                    user!.email,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const PremiumSection(),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: Text(l10n.actualSpend),
            subtitle: Text(l10n.actualSpendSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/spend'),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: Text(l10n.categories),
            subtitle: Text(l10n.categoriesSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/categories'),
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: Text(l10n.incomeCategories),
            subtitle: Text(l10n.incomeCategoriesSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/income-categories'),
          ),
          ListTile(
            leading: const Icon(Icons.savings_outlined),
            title: Text(l10n.savings),
            subtitle: Text(l10n.savingsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/savings'),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(l10n.settings),
            subtitle: Text(l10n.settingsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings'),
          ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.language),
            subtitle: Text(_languageLabel(l10n, settings.languageCode)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final selected = await _pickLanguage(
                context,
                current: settings.languageCode,
              );
              if (selected == null) return;
              await settingsVm.setLanguageCode(
                selected == _systemSentinel ? null : selected,
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.payments_outlined),
            title: Text(l10n.currency),
            subtitle: Text(_currencyLabel(settings.currencyCode)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final selected = await _pickCurrency(
                context,
                current: settings.currencyCode,
              );
              if (selected != null) {
                await settingsVm.setCurrencyCode(selected);
              }
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: Text(l10n.darkMode),
            value: settings.themeMode == ThemeMode.dark,
            onChanged: (enabled) {
              settingsVm.setThemeMode(
                enabled ? ThemeMode.dark : ThemeMode.light,
              );
            },
          ),
          const Divider(height: 32),
          ListTile(
            leading: Icon(Icons.logout, color: theme.colorScheme.error),
            title: Text(
              l10n.signOut,
              style: TextStyle(color: theme.colorScheme.error),
            ),
            onTap: () => ref.read(authViewModelProvider.notifier).signOut(),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAvatar(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final hasAvatar =
        ref.read(avatarStoreProvider).readRelativeName() != null;
    final action = await showModalBottomSheet<_AvatarAction>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(l10n.chooseFromGallery),
                onTap: () =>
                    Navigator.pop(context, _AvatarAction.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(l10n.takePhoto),
                onTap: () =>
                    Navigator.pop(context, _AvatarAction.camera),
              ),
              if (hasAvatar)
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: Text(l10n.removePhoto),
                  onTap: () =>
                      Navigator.pop(context, _AvatarAction.remove),
                ),
            ],
          ),
        );
      },
    );
    if (action == null) return;

    final store = ref.read(avatarStoreProvider);
    if (action == _AvatarAction.remove) {
      await store.clear();
      ref.invalidate(profileAvatarFileProvider);
      return;
    }

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: action == _AvatarAction.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (picked == null) return;
    await store.importFromPath(picked.path);
    ref.invalidate(profileAvatarFileProvider);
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

enum _AvatarAction { gallery, camera, remove }
