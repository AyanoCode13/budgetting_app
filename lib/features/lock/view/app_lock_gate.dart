import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../view_model/app_lock_view_model.dart';

/// Full-screen lock overlay when the app is locked locally.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> {
  final _pinController = TextEditingController();
  var _obscure = true;
  var _biometricPrompted = false;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(appLockViewModelProvider);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final vm = ref.read(appLockViewModelProvider.notifier);

    ref.listen(appLockViewModelProvider, (previous, next) {
      if (next.locked && !(previous?.locked ?? false)) {
        _biometricPrompted = false;
        _pinController.clear();
      }
      if (!next.locked) {
        _biometricPrompted = false;
      }
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        vm.clearError();
      }
    });

    if (!lock.locked) return widget.child;

    if (!_biometricPrompted &&
        lock.biometricEnabled &&
        lock.biometricAvailable) {
      _biometricPrompted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        vm.unlockWithBiometric(reason: l10n.appLockBiometricReason);
      });
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        Material(
          color: theme.colorScheme.surface,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 48,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.appLockTitle,
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.appLockSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _pinController,
                    obscureText: _obscure,
                    keyboardType: TextInputType.number,
                    maxLength: 8,
                    decoration: InputDecoration(
                      labelText: l10n.appLockPinLabel,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    onSubmitted: (_) => _submitPin(vm),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => _submitPin(vm),
                    child: Text(l10n.appLockUnlock),
                  ),
                  if (lock.biometricEnabled && lock.biometricAvailable) ...[
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () => vm.unlockWithBiometric(
                        reason: l10n.appLockBiometricReason,
                      ),
                      icon: const Icon(Icons.fingerprint),
                      label: Text(l10n.appLockUseBiometric),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submitPin(AppLockViewModel vm) async {
    final pin = _pinController.text.trim();
    final ok = await vm.unlockWithPin(pin);
    if (ok) _pinController.clear();
  }
}
