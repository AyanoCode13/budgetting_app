import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/env.dart';
import '../../settings/view_model/settings_view_model.dart';
import 'auth_view_model.dart';

class RegisterUiState {
  const RegisterUiState({
    this.name = '',
    this.email = '',
    this.password = '',
    this.isSubmitting = false,
    this.errorMessage,
  });

  final String name;
  final String email;
  final String password;
  final bool isSubmitting;
  final String? errorMessage;

  RegisterUiState copyWith({
    String? name,
    String? email,
    String? password,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RegisterUiState(
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final registerViewModelProvider =
    StateNotifierProvider.autoDispose<RegisterViewModel, RegisterUiState>(
  (ref) => RegisterViewModel(ref),
);

class RegisterViewModel extends StateNotifier<RegisterUiState> {
  RegisterViewModel(this._ref) : super(const RegisterUiState());

  final Ref _ref;

  void setName(String value) =>
      state = state.copyWith(name: value, clearError: true);

  void setEmail(String value) =>
      state = state.copyWith(email: value, clearError: true);

  void setPassword(String value) =>
      state = state.copyWith(password: value, clearError: true);

  String? validateName(String? value) {
    final l10n = _ref.read(appLocalizationsProvider);
    if (value == null || value.trim().isEmpty) return l10n.nameRequired;
    return null;
  }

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
    await _ref.read(authViewModelProvider.notifier).signUp(
          email: state.email.trim(),
          password: state.password,
          name: state.name.trim(),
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
