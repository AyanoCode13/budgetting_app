import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/user.dart';
import 'auth_dio_adapter.dart';

class AuthSession {
  const AuthSession({
    required this.user,
    required this.jwt,
    required this.sessionToken,
  });

  final AppUser user;
  final String jwt;
  final String sessionToken;
}

/// Result of starting Neon Managed Auth's Google redirect flow.
class GoogleOAuthStart {
  const GoogleOAuthStart({
    required this.url,
    this.challengeCookie,
  });

  final String url;

  /// Cookie jar value from the sign-in POST (challenge). Required later for
  /// `neon_auth_session_verifier` exchange on mobile.
  final String? challengeCookie;
}

class AuthClient {
  AuthClient({
    required String baseUrl,
    Dio? dio,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl.endsWith('/')
                    ? baseUrl.substring(0, baseUrl.length - 1)
                    : baseUrl,
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                  // Neon Managed Auth / Better Auth require Origin on POSTs from
                  // non-browser clients (Flutter). Browsers set Origin themselves.
                  if (!kIsWeb) 'Origin': 'http://localhost',
                },
                validateStatus: (status) =>
                    status != null && status >= 200 && status < 500,
              ),
            ) {
    if (dio == null) {
      configureAuthDio(_dio);
    }
  }

  final Dio _dio;

  Future<AuthSession> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    final response = await _dio.post<dynamic>(
      '/sign-up/email',
      data: {
        'email': email,
        'password': password,
        'name': name,
      },
    );
    return _completeAuth(response);
  }

  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<dynamic>(
      '/sign-in/email',
      data: {
        'email': email,
        'password': password,
      },
    );
    return _completeAuth(response);
  }

  /// Completes Google sign-in with a Google ID token (no browser redirect).
  Future<AuthSession> signInWithGoogleIdToken({
    required String idToken,
    String? accessToken,
  }) async {
    final response = await _dio.post<dynamic>(
      '/sign-in/social',
      data: {
        'provider': 'google',
        'disableRedirect': true,
        'requestSignUp': true,
        'idToken': {
          'token': idToken,
          if (accessToken != null && accessToken.isNotEmpty)
            'accessToken': accessToken,
        },
      },
    );

    if (response.statusCode != null && response.statusCode! >= 400) {
      throw AuthException(_errorMessage(response));
    }

    final data = _asStringKeyedMap(response.data);
    if (data == null) {
      throw AuthException(
        'Unexpected Google auth response (${response.statusCode}).',
      );
    }

    try {
      return await _completeAuth(response);
    } on AuthException catch (first) {
      final nested = _asStringKeyedMap(data['data']);
      // With disableRedirect:true, the authorize-URL branch still sets
      // redirect:false and only returns `url` — meaning idToken was ignored.
      final url = _asString(data['url']) ?? _asString(nested?['url']);
      if (url != null || data.containsKey('redirect')) {
        throw AuthException(
          'Neon Auth did not accept the Google ID token '
          '(got authorize/redirect payload instead of a session). '
          'In Neon Console → Auth → Google, use the Web OAuth client ID + '
          'secret that match GOOGLE_CLIENT_ID (token audience). '
          'Body keys: ${data.keys.join(', ')}.',
        );
      }
      throw AuthException(
        '${first.message} Body keys: ${data.keys.join(', ')}. '
        '${_errorMessage(response)}',
      );
    }
  }

  /// Starts OAuth redirect flow. Returns the provider URL (+ challenge cookie).
  ///
  /// Neon Managed Auth currently ignores `idToken` on `/sign-in/social` and
  /// always returns an authorize URL, so mobile/web both use this redirect path.
  Future<GoogleOAuthStart> startGoogleOAuthRedirect({
    required String callbackURL,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/sign-in/social',
      data: {
        'provider': 'google',
        'callbackURL': callbackURL,
        'newUserCallbackURL': callbackURL,
        'errorCallbackURL': callbackURL,
        'disableRedirect': true,
        // Same path for Sign in and Sign up: create the Neon user on first
        // Google success when none exists yet.
        'requestSignUp': true,
        // Prefer the Google account picker when Managed Auth forwards this.
        'additionalParams': {'prompt': 'select_account'},
      },
    );
    if (response.statusCode != null && response.statusCode! >= 400) {
      throw AuthException(_errorMessage(response));
    }
    final data = response.data ?? const {};
    final url = data['url'] as String? ??
        data['data']?['url'] as String? ??
        data['redirect'] as String?;
    if (url == null || url.isEmpty) {
      throw AuthException('Google OAuth did not return a redirect URL.');
    }
    final challengeCookie = _extractChallengeCookie(response);
    if (challengeCookie == null || challengeCookie.isEmpty) {
      throw AuthException(
        'Google sign-in did not return a session challenge cookie. '
        'Check NEON_AUTH_URL and try again.',
      );
    }
    return GoogleOAuthStart(
      url: url,
      challengeCookie: challengeCookie,
    );
  }

  /// Completes OAuth after Neon redirects back with `neon_auth_session_verifier`.
  Future<AuthSession> completeGoogleOAuthVerifier({
    required String verifier,
    String? challengeCookie,
  }) async {
    final headers = <String, dynamic>{};
    if (challengeCookie != null && challengeCookie.isNotEmpty) {
      headers['Cookie'] = challengeCookie;
    }

    // New / scaled-to-zero Auth hosts can return 503 briefly after the browser
    // callback; retry before failing the sign-in.
    late Response<dynamic> response;
    DioException? lastTransient;
    for (var attempt = 0; attempt < 6; attempt++) {
      try {
        response = await _dio.get<dynamic>(
          '/get-session',
          queryParameters: {'neon_auth_session_verifier': verifier},
          options: Options(headers: headers),
        );
        lastTransient = null;
        break;
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        final transient = status == 503 ||
            e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout;
        if (!transient || attempt == 5) {
          if (status == 503) {
            throw AuthException(
              'Auth service is temporarily unavailable (503). Try again in a moment.',
            );
          }
          rethrow;
        }
        lastTransient = e;
        await Future<void>.delayed(Duration(milliseconds: 700 * (attempt + 1)));
      }
    }
    if (lastTransient != null) {
      throw AuthException(
        'Auth service is temporarily unavailable (503). Try again in a moment.',
      );
    }
    if (response.statusCode != null && response.statusCode! >= 400) {
      throw AuthException(_errorMessage(response));
    }

    // Prefer the same parsing as a normal get-session (JWT header + cookie).
    try {
      return await _sessionFromGetSessionResponse(
        response,
        challengeCookie: challengeCookie,
      );
    } on AuthException {
      return _completeAuth(response);
    }
  }

  Future<AuthSession> _sessionFromGetSessionResponse(
    Response<dynamic> response, {
    String? challengeCookie,
  }) async {
    final data = _asStringKeyedMap(response.data);
    if (data == null || data.isEmpty) {
      throw AuthException('OAuth verifier exchange returned an empty session.');
    }

    final nested = _asStringKeyedMap(data['data']);
    final sessionJson = _asStringKeyedMap(data['session']) ??
        _asStringKeyedMap(nested?['session']);
    final userJson = _asStringKeyedMap(data['user']) ??
        _asStringKeyedMap(nested?['user']) ??
        _asStringKeyedMap(sessionJson?['user']);
    if (userJson == null) {
      throw AuthException('OAuth verifier exchange did not return a user.');
    }

    final jwt = _extractJwt(response, data);
    final sessionToken = _signedSessionToken(_extractSessionToken(response)) ??
        _signedSessionToken(_asString(sessionJson?['token'])) ??
        _signedSessionToken(_asString(sessionJson?['session_token']));

    if (jwt != null &&
        jwt.isNotEmpty &&
        sessionToken != null &&
        sessionToken.isNotEmpty) {
      return AuthSession(
        user: AppUser.fromJson(userJson),
        jwt: jwt,
        sessionToken: sessionToken,
      );
    }

    // Follow-up get-session with the new session cookie if present.
    final followUp = await getSession(sessionToken);
    if (followUp != null) return followUp;

    if (jwt == null || jwt.isEmpty) {
      throw AuthException(
        'OAuth succeeded but no JWT was returned. '
        'Challenge cookie present: ${challengeCookie != null}.',
      );
    }
    throw AuthException(
      'OAuth succeeded but no signed session cookie was returned.',
    );
  }

  Future<AuthSession?> getSession([String? sessionToken]) async {
    final headers = <String, dynamic>{};
    // Web: never set Cookie (forbidden request header → OperationError). Rely on
    // withCredentials so the browser sends the HttpOnly session cookie.
    // Mobile: attach the signed session cookie only. Do NOT send the session id
    // as Authorization Bearer — Neon returns 200 + empty body (no JWT) for that,
    // which previously made refresh clear a valid Data API JWT.
    final usable = _signedSessionToken(sessionToken);
    if (!kIsWeb && usable != null) {
      headers['Cookie'] = _sessionCookie(usable);
    }

    final response = await _dio.get<dynamic>(
      '/get-session',
      options: Options(headers: headers),
    );

    if (response.statusCode == 401) {
      return null;
    }
    if (response.statusCode != null && response.statusCode! >= 400) {
      throw AuthException(_errorMessage(response));
    }

    final data = _asStringKeyedMap(response.data);
    // Bare/invalid session cookies often yield HTTP 200 with a JSON `null` body
    // and no set-auth-jwt — treat as unauthenticated, not a hard failure.
    if (data == null || data.isEmpty) return null;

    final nested = _asStringKeyedMap(data['data']);
    final sessionJson = _asStringKeyedMap(data['session']) ??
        _asStringKeyedMap(nested?['session']);
    final userJson = _asStringKeyedMap(data['user']) ??
        _asStringKeyedMap(nested?['user']) ??
        _asStringKeyedMap(sessionJson?['user']);
    if (userJson == null) return null;

    final jwt = _extractJwt(response, data);
    // Keep the signed cookie value when possible; body `token` is often
    // the bare id without the signature segment required by /get-session.
    final incoming = usable ?? '';
    final refreshedSession = _signedSessionToken(_extractSessionToken(response)) ??
        (incoming.contains('.')
            ? incoming
            : _signedSessionToken(_asString(sessionJson?['token'])));

    if (jwt == null || jwt.isEmpty) {
      throw AuthException('Session refresh did not return a JWT.');
    }
    // Web: HttpOnly Set-Cookie is not readable from JS. The browser cookie jar
    // still authenticates subsequent /get-session calls via withCredentials.
    if (kIsWeb) {
      return AuthSession(
        user: AppUser.fromJson(userJson),
        jwt: jwt,
        sessionToken: refreshedSession ?? 'web.cookie',
      );
    }
    if (refreshedSession == null || refreshedSession.isEmpty) {
      throw AuthException('Session refresh did not return a session token.');
    }

    return AuthSession(
      user: AppUser.fromJson(userJson),
      jwt: jwt,
      sessionToken: refreshedSession,
    );
  }

  Future<void> signOut(String sessionToken) async {
    final headers = <String, dynamic>{};
    if (!kIsWeb) {
      headers['Cookie'] = _sessionCookie(sessionToken);
    }
    await _dio.post<void>(
      '/sign-out',
      data: const <String, dynamic>{},
      options: Options(headers: headers),
    );
  }

  /// Neon returns the session cookie on sign-in/up, but the Data API JWT is
  /// usually only on a follow-up `/get-session` (`set-auth-jwt` header).
  Future<AuthSession> _completeAuth(Response<dynamic> response) async {
    if (response.statusCode != null && response.statusCode! >= 400) {
      throw AuthException(_errorMessage(response));
    }

    final data = _asStringKeyedMap(response.data);
    if (data == null) {
      throw AuthException('Empty auth response.');
    }

    final nested = _asStringKeyedMap(data['data']);
    final sessionJson = _asStringKeyedMap(data['session']) ??
        _asStringKeyedMap(nested?['session']);
    final userJson = _asStringKeyedMap(data['user']) ??
        _asStringKeyedMap(nested?['user']) ??
        _asStringKeyedMap(sessionJson?['user']);

    // Prefer the full Set-Cookie value (`id.signature`). Neon/Better Auth also
    // returns a top-level body `token` that is the bare id — that alone cannot
    // authenticate `/get-session` or mint a Data API JWT.
    final sessionToken = _signedSessionToken(_extractSessionToken(response)) ??
        _signedSessionToken(_asString(sessionJson?['token'])) ??
        _signedSessionToken(_asString(sessionJson?['session_token'])) ??
        _signedSessionToken(_asString(data['token'])) ??
        _signedSessionToken(_asString(nested?['token']));

    final jwt = _extractJwt(response, data);
    if (userJson != null &&
        jwt != null &&
        sessionToken != null &&
        sessionToken.isNotEmpty) {
      return AuthSession(
        user: AppUser.fromJson(userJson),
        jwt: jwt,
        sessionToken: sessionToken,
      );
    }

    // Web: browser cookie jar only. Mobile: explicit Cookie header.
    final session = await getSession(kIsWeb ? null : sessionToken);
    if (session != null) {
      return session;
    }

    if (userJson == null) {
      throw AuthException('Auth response missing user.');
    }
    if (sessionToken == null) {
      throw AuthException(
        'Auth response missing signed session cookie. '
        'Check that Set-Cookie is visible to the HTTP client.',
      );
    }
    throw AuthException(
      'Auth succeeded but no JWT was returned from /get-session. '
      'Confirm Managed Better Auth is enabled for this branch.',
    );
  }

  String? _asString(Object? value) {
    if (value is String && value.isNotEmpty) return value;
    return null;
  }

  Map<String, dynamic>? _asStringKeyedMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, val) => MapEntry(key.toString(), val));
    }
    return null;
  }

  String? _extractJwt(Response response, Map<String, dynamic> data) {
    final headerJwt = response.headers.value('set-auth-jwt') ??
        response.headers.value('Set-Auth-Jwt') ??
        response.headers.value('set-auth-token') ??
        response.headers.value('Set-Auth-Token');
    if (_isJwt(headerJwt)) return headerJwt;

    // Never treat the Better Auth session id as a JWT (Data API rejects it).
    final candidates = <Object?>[
      data['access_token'],
      _asStringKeyedMap(data['session'])?['access_token'],
      _asStringKeyedMap(_asStringKeyedMap(data['data'])?['session'])?['access_token'],
    ];
    for (final candidate in candidates) {
      if (_isJwt(candidate)) return candidate as String;
    }
    return null;
  }

  bool _isJwt(Object? value) {
    if (value is! String || value.isEmpty) return false;
    // Compact JWS: header.payload.signature
    final parts = value.split('.');
    return parts.length == 3 && value.startsWith('eyJ');
  }

  String? _extractSessionToken(Response response) {
    final setCookie = response.headers['set-cookie'];
    if (setCookie == null) return null;

    for (final raw in setCookie) {
      final match = RegExp(
        r'(?:__Secure-)?(?:neon-auth\.session_token|better-auth\.session_token)=([^;]+)',
      ).firstMatch(raw);
      if (match != null) {
        return _signedSessionToken(Uri.decodeComponent(match.group(1)!));
      }
    }
    return null;
  }

  /// Neon sets a short-lived challenge cookie on `/sign-in/social` (note the
  /// historical `session_challange` spelling in some builds).
  String? _extractChallengeCookie(Response response) {
    final setCookie = response.headers['set-cookie'];
    if (setCookie == null || setCookie.isEmpty) return null;

    // Some stacks join multiple Set-Cookie values with commas.
    final chunks = <String>[];
    for (final raw in setCookie) {
      chunks.addAll(
        raw.split(RegExp(r',(?=\s*(?:__Secure-)?(?:neon-auth|better-auth)\.)')),
      );
    }

    final parts = <String>[];
    final seen = <String>{};
    for (final raw in chunks) {
      final match = RegExp(
        r'((?:__Secure-)?(?:neon-auth|better-auth)\.session_chall?ange)=([^;]+)',
        caseSensitive: false,
      ).firstMatch(raw.trim());
      if (match != null) {
        final part = '${match.group(1)}=${match.group(2)}';
        if (seen.add(part)) parts.add(part);
      }
    }
    if (parts.isEmpty) return null;
    return parts.join('; ');
  }

  /// Neon session cookies are `id.signature`. Reject bare ids from JSON `token`.
  String? _signedSessionToken(String? token) {
    if (token == null || token.isEmpty) return null;
    if (!token.contains('.')) return null;
    return token;
  }

  String _sessionCookie(String sessionToken) {
    return '__Secure-neon-auth.session_token=$sessionToken';
  }

  String _errorMessage(Response response) {
    final data = response.data;
    if (data is Map) {
      final message = data['message'] ?? data['error'] ?? data['code'];
      if (message != null) return message.toString();
    }
    return 'Auth request failed (${response.statusCode}).';
  }
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
