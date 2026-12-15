import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../view_model/app_lock_view_model.dart';

Future<void> showAppLockSetupSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => const _AppLockSetupSheet(),
  );
}

class _AppLockSetupSheet extends ConsumerStatefulWidget {
  const _AppLockSetupSheet();

  @override
  ConsumerState<_AppLockSetupSheet> createState() => _AppLockSetupSheetState();
}

class _AppLockSetupSheetState extends ConsumerState<_AppLockSetupSheet> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  final _disablePinController = TextEditingController();
  var _useBiometric = true;
  var _busy = false;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    _disablePinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lock = ref.watch(appLockViewModelProvider);
    final vm = ref.read(appLockViewModelProvider.notifier);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.appLockTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            l10n.appLockSettingsHelp,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
          if (!lock.enabled) ...[
            TextField(
              controller: _pinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 8,
              decoration: InputDecoration(
                labelText: l10n.appLockPinLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _confirmController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 8,
              decoration: InputDecoration(
                labelText: l10n.appLockPinConfirm,
                border: const OutlineInputBorder(),
              ),
            ),
            if (lock.biometricAvailable)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.appLockEnableBiometric),
                value: _useBiometric,
                onChanged: (v) => setState(() => _useBiometric = v),
              ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _busy
                  ? null
                  : () async {
                      final pin = _pinController.text.trim();
                      final confirm = _confirmController.text.trim();
                      if (pin != confirm) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.appLockPinMismatch)),
                        );
                        return;
                      }
                      setState(() => _busy = true);
                      final error = await vm.enableWithPin(
                        pin,
                        useBiometric: _useBiometric && lock.biometricAvailable,
                      );
                      if (!context.mounted) return;
                      setState(() => _busy = false);
                      if (error != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(error)),
                        );
                        return;
                      }
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.appLockEnabled)),
                      );
                    },
              child: Text(l10n.appLockEnable),
            ),
          ] else ...[
            if (lock.biometricAvailable)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.appLockEnableBiometric),
                value: lock.biometricEnabled,
                onChanged: (v) => vm.setBiometricEnabled(v),
              ),
            TextField(
              controller: _disablePinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 8,
              decoration: InputDecoration(
                labelText: l10n.appLockPinToDisable,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () async {
                      setState(() => _busy = true);
                      await vm.disable(pin: _disablePinController.text.trim());
                      if (!context.mounted) return;
                      setState(() => _busy = false);
                      final err = ref.read(appLockViewModelProvider).errorMessage;
                      if (err != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(err)),
                        );
                        vm.clearError();
                        return;
                      }
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.appLockDisabled)),
                      );
                    },
              child: Text(l10n.appLockDisable),
            ),
          ],
        ],
      ),
    );
  }
}
