import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/env.dart';
import '../../settings/view_model/settings_view_model.dart';
import 'auth_view_model.dart';

class LoginUiState {
  const LoginUiState({
    this.email = '',
    this.password = '',
    this.isSubmitting = false,
    this.errorMessage,
  });

  final String email;
  final String password;
  final bool isSubmitting;
  final String? errorMessage;

  LoginUiState copyWith({
    String? email,
    String? password,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LoginUiState(
      email: email ?? this.email,
      password: password ?? this.password,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final loginViewModelProvider =
    StateNotifierProvider.autoDispose<LoginViewModel, LoginUiState>((ref) {
  return LoginViewModel(ref);
});

class LoginViewModel extends StateNotifier<LoginUiState> {
  LoginViewModel(this._ref) : super(const LoginUiState());

  final Ref _ref;

  void setEmail(String value) =>
      state = state.copyWith(email: value, clearError: true);

  void setPassword(String value) =>
      state = state.copyWith(password: value, clearError: true);

  String? validateEmail(String? value) {
    final l10n = _ref.read(appLocalizationsProvider);
    if (value == null || !value.contains('@')) return l10n.emailInvalid;
    return null;
  }

  String? validatePassword(String? value) {
    final l10n = _ref.read(appLocalizationsProvider);
    if (value == null || value.length < 8) return l10n.passwordTooShort;
    return null;
  }

  Future<bool> submit() async {
    final l10n = _ref.read(appLocalizationsProvider);
    if (!Env.isConfigured) {
      state = state.copyWith(errorMessage: l10n.neonNotConfigured);
      return false;
    }

    state = state.copyWith(isSubmitting: true, clearError: true);
    await _ref.read(authViewModelProvider.notifier).signIn(
          email: state.email.trim(),
          password: state.password,
        );

    final auth = _ref.read(authViewModelProvider);
    if (auth.hasError) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: auth.error.toString(),
      );
      return false;
    }

    state = state.copyWith(isSubmitting: false);
    return auth.valueOrNull != null;
  }
}
