import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../config/env.dart';
import '../../../data/auth/auth_client.dart';
import '../../../data/notifications/reminder_scheduler.dart';
import '../../../di/providers.dart';
import '../../../domain/models/user.dart';
import '../../home/view_model/home_view_model.dart';
import '../../savings/view_model/saving_goal_list_view_model.dart';
import '../../spend/view_model/spend_transactions_controller.dart';
import '../view/oauth_browser.dart' show oauthCallbackURL;
import '../view/oauth_redirect.dart';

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
      _invalidateSessionData();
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
      _invalidateSessionData();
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
      _invalidateSessionData();
      await _ref.read(reminderSchedulerProvider).rescheduleAll();
    }
  }

  /// Google sign-in via Neon Managed Auth browser OAuth.
  ///
  /// Neon Managed Auth ignores Google ID tokens on `/sign-in/social` (always
  /// returns an authorize URL), so mobile goes straight to browser OAuth +
  /// [openOAuth] loopback callback with `requestSignUp: true`.
  ///
  /// Web: full-page redirect OAuth.
  Future<void> signInWithGoogle({
    Future<String?> Function(String url)? openOAuth,
  }) async {
    if (kIsWeb) {
      state = const AsyncValue.loading();
      state = await AsyncValue.guard(() async {
        final callbackURL =
            Uri.base.replace(fragment: '', query: '').toString();
        final start = await _ref
            .read(authRepositoryProvider)
            .startGoogleOAuthRedirect(callbackURL: callbackURL);
        navigateToOAuthUrl(start.url);
        return null;
      });
      return;
    }

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      try {
        return await _signInWithGoogleBrowser(openOAuth: openOAuth);
      } on DioException catch (e) {
        throw _mapDioException(e);
      }
    });
    if (state.asData?.value != null) {
      _invalidateSessionData();
      await _ref.read(reminderSchedulerProvider).rescheduleAll();
    }
  }

  Future<AppUser> _signInWithGoogleBrowser({
    Future<String?> Function(String url)? openOAuth,
  }) async {
    if (openOAuth == null) {
      throw AuthException('Google Sign-In requires an OAuth browser handler.');
    }

    final start = await _ref
        .read(authRepositoryProvider)
        .startGoogleOAuthRedirect(callbackURL: oauthCallbackURL);
    final verifier = await openOAuth(start.url);
    if (verifier == null || verifier.isEmpty) {
      throw AuthException('Google Sign-In was canceled.');
    }
    return _ref.read(authRepositoryProvider).completeGoogleOAuthVerifier(
          verifier: verifier,
          challengeCookie: start.challengeCookie,
        );
  }

  Future<void> signOut() async {
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    await _ref.read(authRepositoryProvider).signOut();
    await _ref.read(entityListCacheProvider).clearAll();
    _invalidateSessionData();
    state = const AsyncValue.data(null);
  }

  /// Drop keepAlive list providers so home/expenses refetch with the new JWT.
  void _invalidateSessionData() {
    _ref.invalidate(incomesModelProvider);
    _ref.invalidate(expensesModelProvider);
    _ref.invalidate(categoriesModelProvider);
    _ref.invalidate(incomeCategoriesModelProvider);
    _ref.invalidate(savingGoalsModelProvider);
    _ref.invalidate(spendTransactionsControllerProvider);
    _ref.invalidate(homeViewModelProvider);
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
      _invalidateSessionData();
      await _ref.read(reminderSchedulerProvider).rescheduleAll();
    }
  }

  Future<AppUser> _signInWithGoogleAccount(GoogleSignInAccount account) async {
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw AuthException('Google did not return an ID token.');
    }
    String? accessToken;
    try {
      final authz = await account.authorizationClient
          .authorizationForScopes(const ['email', 'profile', 'openid']);
      accessToken = authz?.accessToken;
    } catch (_) {}
    return _ref.read(authRepositoryProvider).signInWithGoogleIdToken(
          idToken: idToken,
          accessToken: accessToken,
        );
  }

  AuthException _mapDioException(DioException e) {
    final status = e.response?.statusCode;
    final uri = e.requestOptions.uri.toString();
    if (status == 404) {
      if (uri.contains('/callback/google')) {
        return AuthException(
          'NEON_AUTH_URL must end at /neondb/auth (not /callback/google). '
          'Fix tool/local.env and rebuild.',
        );
      }
      if (uri.contains('apirest') || uri.contains('/rest/v1')) {
        return AuthException(
          'Data API returned 404 ($uri). Apply db/migrations on this Neon '
          'database, then try Google sign-in again.',
        );
      }
      return AuthException('Not found (404): $uri');
    }
    if (status == 503) {
      return AuthException(
        'Auth service temporarily unavailable (503). Try again in a moment.',
      );
    }
    return AuthException(
      'Request failed${status != null ? ' ($status)' : ''}: $uri',
    );
  }
}
