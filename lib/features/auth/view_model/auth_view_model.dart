import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../config/env.dart';
import '../../../data/auth/auth_client.dart';
import '../../../data/notifications/reminder_scheduler.dart';
import '../../../di/providers.dart';
import '../../../domain/models/user.dart';

const _restoreTimeout = Duration(seconds: 20);

final authViewModelProvider =
    StateNotifierProvider<AuthViewModel, AsyncValue<AppUser?>>((ref) {
  final vm = AuthViewModel(ref);
  ref.onDispose(vm.disposeGoogle);
  return vm;
});

class AuthViewModel extends StateNotifier<AsyncValue<AppUser?>> {
  AuthViewModel(this._ref, {bool restoreOnStart = true})
      : super(const AsyncValue.loading()) {
    if (restoreOnStart) {
      _restore();
    }
  }

  final Ref _ref;
  bool _googleInitialized = false;
  StreamSubscription<GoogleSignInAuthenticationEvent>? _googleAuthSub;

  Future<void> _restore() async {
    state = const AsyncValue.loading();
    // Avoid reading authClientProvider (throws) when dart-defines are missing,
    // and catch sync errors inside the guard so we never stay stuck on loading.
    if (!Env.isConfigured) {
      state = const AsyncValue.data(null);
      return;
    }
    state = await AsyncValue.guard(
      () => _ref
          .read(authRepositoryProvider)
          .restoreSession()
          .timeout(_restoreTimeout),
    );
    if (state.asData?.value != null) {
      await _ref.read(reminderSchedulerProvider).rescheduleAll();
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _ref.read(authRepositoryProvider).signIn(
            email: email,
            password: password,
          ),
    );
    if (state.asData?.value != null) {
      await _ref.read(reminderSchedulerProvider).rescheduleAll();
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _ref.read(authRepositoryProvider).signUp(
            email: email,
            password: password,
            name: name,
          ),
    );
    if (state.asData?.value != null) {
      await _ref.read(reminderSchedulerProvider).rescheduleAll();
    }
  }

  Future<void> signInWithGoogle() async {
    if (!Env.isGoogleConfigured) {
      state = AsyncValue.error(
        AuthException(
          'Set GOOGLE_CLIENT_ID (Web client ID) via --dart-define, '
          'and configure the same Client ID in Neon Auth → OAuth → Google.',
        ),
        StackTrace.current,
      );
      return;
    }

    await ensureGoogleInitialized();
    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      // Web uses the GIS renderButton + authenticationEvents instead.
      return;
    }

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      try {
        final account = await GoogleSignIn.instance.authenticate(
          scopeHint: const ['email', 'profile'],
        );
        return _signInWithGoogleAccount(account);
      } on GoogleSignInException catch (e) {
        throw _mapGoogleException(e);
      }
    });
    if (state.asData?.value != null) {
      await _ref.read(reminderSchedulerProvider).rescheduleAll();
    }
  }

  Future<void> signOut() async {
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    await _ref.read(authRepositoryProvider).signOut();
    await _ref.read(entityListCacheProvider).clearAll();
    state = const AsyncValue.data(null);
  }

  Future<void> ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    if (!Env.isGoogleConfigured) return;

    // Web uses clientId only; serverClientId is Android/iOS (ID token audience).
    await GoogleSignIn.instance.initialize(
      clientId: kIsWeb ? Env.googleClientId : null,
      serverClientId: kIsWeb ? null : Env.googleClientId,
    );

    if (kIsWeb) {
      await _googleAuthSub?.cancel();
      _googleAuthSub =
          GoogleSignIn.instance.authenticationEvents.listen((event) {
        if (event is GoogleSignInAuthenticationEventSignIn) {
          unawaited(_completeWebGoogleSignIn(event.user));
        }
      });
    }

    _googleInitialized = true;
  }

  void disposeGoogle() {
    unawaited(_googleAuthSub?.cancel());
    _googleAuthSub = null;
  }

  Future<void> _completeWebGoogleSignIn(GoogleSignInAccount account) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _signInWithGoogleAccount(account));
    if (state.asData?.value != null) {
      await _ref.read(reminderSchedulerProvider).rescheduleAll();
    }
  }

  Future<AppUser> _signInWithGoogleAccount(GoogleSignInAccount account) async {
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw AuthException('Google did not return an ID token.');
    }
    return _ref
        .read(authRepositoryProvider)
        .signInWithGoogleIdToken(idToken: idToken);
  }

  AuthException _mapGoogleException(GoogleSignInException e) {
    final detail = e.description ?? '';
    if (detail.contains('reauth failed') ||
        (e.code == GoogleSignInExceptionCode.canceled &&
            detail.contains('16'))) {
      return AuthException(
        'Google Sign-In failed (Android OAuth client / SHA-1). '
        'In Google Cloud Console create an Android OAuth client with '
        'package com.budgeting.budgeting_app and your debug keystore SHA-1. '
        'Keep using the Web client ID as GOOGLE_CLIENT_ID.',
      );
    }
    if (e.code == GoogleSignInExceptionCode.canceled) {
      return AuthException('Google Sign-In was canceled.');
    }
    return AuthException('Google Sign-In failed: $detail');
  }
}
