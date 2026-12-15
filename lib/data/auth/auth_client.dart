import 'package:dio/dio.dart';

import '../../domain/models/user.dart';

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
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
                validateStatus: (status) =>
                    status != null && status >= 200 && status < 500,
              ),
            );

  final Dio _dio;

  Future<AuthSession> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/sign-up/email',
      data: {
        'email': email,
        'password': password,
        'name': name,
      },
    );
    return _parseAuthResponse(response);
  }

  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/sign-in/email',
      data: {
        'email': email,
        'password': password,
      },
    );
    return _parseAuthResponse(response);
  }

  /// Completes Google sign-in with a Google ID token (no browser redirect).
  Future<AuthSession> signInWithGoogleIdToken({
    required String idToken,
    String? accessToken,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/sign-in/social',
      data: {
        'provider': 'google',
        'idToken': {
          'token': idToken,
          'accessToken': ?accessToken,
        },
      },
    );
    return _parseAuthResponse(response);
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

  Future<AuthSession?> getSession(String sessionToken) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/get-session',
      options: Options(
        headers: {
          'Cookie': _sessionCookie(sessionToken),
        },
      ),
    );

    if (response.statusCode == 401 || response.data == null) {
      return null;
    }
    if (response.statusCode != null && response.statusCode! >= 400) {
      throw AuthException(_errorMessage(response));
    }

    final data = response.data!;
    if (data.isEmpty || data['user'] == null) return null;

    final jwt = _extractJwt(response, data);
    final userJson = data['user'] as Map<String, dynamic>;
    final refreshedSession = _extractSessionToken(response) ?? sessionToken;

    if (jwt == null || jwt.isEmpty) {
      throw AuthException('Session refresh did not return a JWT.');
    }

    return AuthSession(
      user: AppUser.fromJson(userJson),
      jwt: jwt,
      sessionToken: refreshedSession,
    );
  }

  Future<void> signOut(String sessionToken) async {
    await _dio.post<void>(
      '/sign-out',
      options: Options(
        headers: {
          'Cookie': _sessionCookie(sessionToken),
        },
      ),
    );
  }

  AuthSession _parseAuthResponse(Response<Map<String, dynamic>> response) {
    if (response.statusCode != null && response.statusCode! >= 400) {
      throw AuthException(_errorMessage(response));
    }

    final data = response.data;
    if (data == null) {
      throw AuthException('Empty auth response.');
    }

    final userJson =
        (data['user'] ?? data['data']?['user']) as Map<String, dynamic>?;
    final sessionJson =
        (data['session'] ?? data['data']?['session']) as Map<String, dynamic>?;

    if (userJson == null) {
      throw AuthException('Auth response missing user.');
    }

    final jwt = _extractJwt(response, data) ??
        sessionJson?['access_token'] as String? ??
        sessionJson?['token'] as String?;
    final sessionToken = _extractSessionToken(response) ??
        sessionJson?['token'] as String? ??
        sessionJson?['session_token'] as String?;

    if (jwt == null || jwt.isEmpty) {
      throw AuthException(
        'Auth succeeded but no JWT was returned. '
        'Ensure Neon Auth JWT plugin is enabled.',
      );
    }
    if (sessionToken == null || sessionToken.isEmpty) {
      throw AuthException('Auth succeeded but no session token was returned.');
    }

    return AuthSession(
      user: AppUser.fromJson(userJson),
      jwt: jwt,
      sessionToken: sessionToken,
    );
  }

  String? _extractJwt(Response response, Map<String, dynamic> data) {
    final headerJwt = response.headers.value('set-auth-jwt') ??
        response.headers.value('Set-Auth-Jwt');
    if (headerJwt != null && headerJwt.isNotEmpty) return headerJwt;

    final session = data['session'] ?? data['data']?['session'];
    if (session is Map<String, dynamic>) {
      final token = session['access_token'] ?? session['token'];
      if (token is String && token.isNotEmpty) return token;
    }
    return null;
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
