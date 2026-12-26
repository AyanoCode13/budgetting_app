import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/env.dart';
import '../../../di/providers.dart';
import '../../../domain/models/premium_entitlement.dart';
import '../../auth/view_model/auth_view_model.dart';
import '../view/checkout_return_url.dart';
import '../view/open_external_url.dart';
import '../view/premium_messages.dart';

class PremiumUiState {
  const PremiumUiState({
    this.entitlement = PremiumEntitlement.free,
    this.isLoading = true,
    this.isBusy = false,
    this.errorMessage,
    this.infoMessage,
  });

  final PremiumEntitlement entitlement;
  final bool isLoading;
  final bool isBusy;
  final String? errorMessage;
  final String? infoMessage;

  bool get isPremium => entitlement.isPremium;

  PremiumUiState copyWith({
    PremiumEntitlement? entitlement,
    bool? isLoading,
    bool? isBusy,
    String? errorMessage,
    String? infoMessage,
    bool clearError = false,
    bool clearInfo = false,
  }) {
    return PremiumUiState(
      entitlement: entitlement ?? this.entitlement,
      isLoading: isLoading ?? this.isLoading,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
    );
  }
}

final premiumViewModelProvider =
    StateNotifierProvider<PremiumViewModel, PremiumUiState>((ref) {
      return PremiumViewModel(ref);
    });

class PremiumViewModel extends StateNotifier<PremiumUiState> {
  PremiumViewModel(this._ref) : super(const PremiumUiState()) {
    _ref.listen(authViewModelProvider, (previous, next) {
      final user = next.asData?.value;
      if (user == null) {
        state = const PremiumUiState(isLoading: false);
        return;
      }
      refreshEntitlement();
    });
    refreshEntitlement();
  }

  final Ref _ref;

  Future<void> refreshEntitlement() async {
    final user = _ref.read(authViewModelProvider).asData?.value;
    if (user == null) {
      state = const PremiumUiState(isLoading: false);
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final entitlement = await _ref
          .read(premiumRepositoryProvider)
          .loadEntitlement(user.id);
      if (!mounted) return;
      state = state.copyWith(
        entitlement: entitlement,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: premiumErrorCode(e),
      );
    }
  }

  Future<bool> startCheckout() async {
    if (!Env.isFunctionConfigured) {
      state = state.copyWith(errorMessage: 'function_not_configured');
      return false;
    }
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    try {
      final returnUrl = currentAppReturnUrl();
      final session = await _ref
          .read(functionClientProvider)
          .createCheckout(successUrl: returnUrl, cancelUrl: returnUrl);
      final opened = await openExternalUrl(session.url);
      if (!mounted) return opened;
      state = state.copyWith(
        isBusy: false,
        infoMessage: opened ? 'checkout_opened' : null,
        errorMessage: opened ? null : 'checkout_open_failed',
        clearError: opened,
      );
      return opened;
    } catch (e) {
      if (!mounted) return false;
      state = state.copyWith(isBusy: false, errorMessage: premiumErrorCode(e));
      return false;
    }
  }

  Future<bool> openBillingPortal() async {
    if (!Env.isFunctionConfigured) {
      state = state.copyWith(errorMessage: 'function_not_configured');
      return false;
    }
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    try {
      final session = await _ref
          .read(functionClientProvider)
          .createPortal(returnUrl: currentAppReturnUrl());
      final opened = await openExternalUrl(session.url);
      if (!mounted) return opened;
      state = state.copyWith(
        isBusy: false,
        infoMessage: opened ? 'portal_opened' : null,
        errorMessage: opened ? null : 'checkout_open_failed',
        clearError: opened,
      );
      return opened;
    } catch (e) {
      if (!mounted) return false;
      state = state.copyWith(isBusy: false, errorMessage: premiumErrorCode(e));
      return false;
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearInfo: true);
  }
}
