import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../config/env.dart';
import '../../../data/auth/auth_client.dart';
import '../../../data/notifications/reminder_scheduler.dart';
import '../../../di/providers.dart';
import '../../../domain/models/user.dart';

final authViewModelProvider =
    StateNotifierProvider<AuthViewModel, AsyncValue<AppUser?>>((ref) {
  return AuthViewModel(ref);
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

  Future<void> _restore() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_ref.read(authRepositoryProvider).restoreSession);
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

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _ensureGoogleInitialized();
      final account = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw AuthException('Google did not return an ID token.');
      }
      return _ref
          .read(authRepositoryProvider)
          .signInWithGoogleIdToken(idToken: idToken);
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

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      clientId: kIsWeb ? Env.googleClientId : null,
      serverClientId: Env.googleClientId,
    );
    _googleInitialized = true;
  }
}
