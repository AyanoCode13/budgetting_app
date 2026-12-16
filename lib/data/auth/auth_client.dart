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

  /// Starts OAuth redirect flow. Returns the provider URL to open.
  Future<String> startGoogleOAuthRedirect({
    required String callbackURL,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/sign-in/social',
      data: {
        'provider': 'google',
        'callbackURL': callbackURL,
        'disableRedirect': false,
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
    return url;
  }

  Future<AuthSession?> getSession([String? sessionToken]) async {
    final headers = <String, dynamic>{};
    // Web: never set Cookie (forbidden request header → OperationError). Rely on
    // withCredentials so the browser sends the HttpOnly session cookie.
    // Mobile: Set-Cookie is readable, so we attach Cookie ourselves.
    if (!kIsWeb && sessionToken != null && sessionToken.isNotEmpty) {
      headers['Cookie'] = _sessionCookie(sessionToken);
      headers['Authorization'] = 'Bearer $sessionToken';
    }

    final response = await _dio.get<dynamic>(
      '/get-session',
      options: Options(headers: headers),
    );

    if (response.statusCode == 401 || response.data == null) {
      return null;
    }
    if (response.statusCode != null && response.statusCode! >= 400) {
      throw AuthException(_errorMessage(response));
    }

    final data = _asStringKeyedMap(response.data);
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
    final incoming = sessionToken ?? '';
    final refreshedSession = _extractSessionToken(response) ??
        (incoming.contains('.')
            ? incoming
            : (_asString(sessionJson?['token']) ?? incoming));

    if (jwt == null || jwt.isEmpty) {
      throw AuthException('Session refresh did not return a JWT.');
    }
    if (refreshedSession.isEmpty) {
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

    // Prefer the full Set-Cookie value (token.signature). Body `token` alone
    // is not enough for `/get-session` on Managed Better Auth.
    final sessionToken = _extractSessionToken(response) ??
        _asString(sessionJson?['token']) ??
        _asString(sessionJson?['session_token']) ??
        _asString(data['token']) ??
        _asString(nested?['token']);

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
      if (kIsWeb &&
          sessionToken != null &&
          sessionToken.isNotEmpty &&
          !session.sessionToken.contains('.')) {
        return AuthSession(
          user: session.user,
          jwt: session.jwt,
          sessionToken: sessionToken,
        );
      }
      return session;
    }

    if (userJson == null) {
      throw AuthException('Auth response missing user.');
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
      if (match != null) return Uri.decodeComponent(match.group(1)!);
    }
    return null;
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
