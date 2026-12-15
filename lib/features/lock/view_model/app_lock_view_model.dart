import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../../di/providers.dart';
import '../../auth/view_model/auth_view_model.dart';
import '../../settings/view_model/settings_view_model.dart';

class AppLockUiState {
  const AppLockUiState({
    this.enabled = false,
    this.biometricEnabled = true,
    this.hasPin = false,
    this.locked = false,
    this.biometricAvailable = false,
    this.errorMessage,
  });

  final bool enabled;
  final bool biometricEnabled;
  final bool hasPin;
  final bool locked;
  final bool biometricAvailable;
  final String? errorMessage;

  AppLockUiState copyWith({
    bool? enabled,
    bool? biometricEnabled,
    bool? hasPin,
    bool? locked,
    bool? biometricAvailable,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AppLockUiState(
      enabled: enabled ?? this.enabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      hasPin: hasPin ?? this.hasPin,
      locked: locked ?? this.locked,
      biometricAvailable: biometricAvailable ?? this.biometricAvailable,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final appLockViewModelProvider =
    StateNotifierProvider<AppLockViewModel, AppLockUiState>((ref) {
  return AppLockViewModel(ref);
});

class AppLockViewModel extends StateNotifier<AppLockUiState> {
  AppLockViewModel(this._ref)
      : _auth = LocalAuthentication(),
        super(const AppLockUiState()) {
    _hydrate();
    _ref.listen(authViewModelProvider, (previous, next) {
      final signedIn = next.valueOrNull != null;
      if (!signedIn) {
        state = state.copyWith(locked: false);
      } else if (state.enabled && state.hasPin) {
        state = state.copyWith(locked: true);
      }
    });
  }

  final Ref _ref;
  final LocalAuthentication _auth;

  Future<void> _hydrate() async {
    final repo = _ref.read(appLockRepositoryProvider);
    final hasPin = await repo.hasPin();
    final biometricAvailable = await _probeBiometrics();
    final enabled = repo.isEnabled() && hasPin;
    final signedIn = _ref.read(authViewModelProvider).valueOrNull != null;
    state = AppLockUiState(
      enabled: enabled,
      biometricEnabled: repo.isBiometricEnabled(),
      hasPin: hasPin,
      locked: enabled && signedIn,
      biometricAvailable: biometricAvailable,
    );
  }

  Future<bool> _probeBiometrics() async {
    if (kIsWeb) return false;
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final supported = await _auth.isDeviceSupported();
      if (!canCheck && !supported) return false;
      final types = await _auth.getAvailableBiometrics();
      return types.isNotEmpty || supported;
    } catch (_) {
      return false;
    }
  }

  void lockIfNeeded() {
    final signedIn = _ref.read(authViewModelProvider).valueOrNull != null;
    if (state.enabled && state.hasPin && signedIn) {
      state = state.copyWith(locked: true, clearError: true);
    }
  }

  void unlock() {
    state = state.copyWith(locked: false, clearError: true);
  }

  Future<bool> unlockWithPin(String pin) async {
    final l10n = _ref.read(appLocalizationsProvider);
    final ok = await _ref.read(appLockRepositoryProvider).verifyPin(pin);
    if (!ok) {
      state = state.copyWith(errorMessage: l10n.appLockWrongPin);
      return false;
    }
    unlock();
    return true;
  }

  Future<bool> unlockWithBiometric({required String reason}) async {
    if (!state.biometricEnabled || !state.biometricAvailable) return false;
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
      );
      if (ok) unlock();
      return ok;
    } catch (_) {
      return false;
    }
  }

  Future<String?> enableWithPin(String pin, {bool useBiometric = true}) async {
    final l10n = _ref.read(appLocalizationsProvider);
    if (pin.length < 4 || pin.length > 8 || int.tryParse(pin) == null) {
      return l10n.appLockPinInvalid;
    }
    final repo = _ref.read(appLockRepositoryProvider);
    await repo.setPin(pin);
    await repo.setBiometricEnabled(useBiometric);
    await repo.setEnabled(true);
    final biometricAvailable = await _probeBiometrics();
    state = state.copyWith(
      enabled: true,
      hasPin: true,
      biometricEnabled: useBiometric,
      biometricAvailable: biometricAvailable,
      locked: false,
      clearError: true,
    );
    return null;
  }

  Future<void> setBiometricEnabled(bool value) async {
    await _ref.read(appLockRepositoryProvider).setBiometricEnabled(value);
    state = state.copyWith(biometricEnabled: value);
  }

  Future<void> disable({required String pin}) async {
    final l10n = _ref.read(appLocalizationsProvider);
    final ok = await _ref.read(appLockRepositoryProvider).verifyPin(pin);
    if (!ok) {
      state = state.copyWith(errorMessage: l10n.appLockWrongPin);
      return;
    }
    await _ref.read(appLockRepositoryProvider).disable();
    state = state.copyWith(
      enabled: false,
      hasPin: false,
      locked: false,
      clearError: true,
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}
