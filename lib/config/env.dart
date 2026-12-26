/// Runtime config via `--dart-define`.
///
/// Example:
/// ```
/// flutter run \
///   --dart-define=NEON_DATA_API_URL=https://....apirest..../neondb/rest/v1 \
///   --dart-define=NEON_AUTH_URL=https://....neonauth..../neondb/auth \
///   --dart-define=NEON_FUNCTION_URL=https://....neonfunctions.... \
///   --dart-define=GOOGLE_CLIENT_ID=xxxxx.apps.googleusercontent.com
/// ```
class Env {
  static const _neonDataApiUrlRaw = String.fromEnvironment(
    'NEON_DATA_API_URL',
    defaultValue: '',
  );

  static const _neonAuthUrlRaw = String.fromEnvironment(
    'NEON_AUTH_URL',
    defaultValue: '',
  );

  static const _neonFunctionUrlRaw = String.fromEnvironment(
    'NEON_FUNCTION_URL',
    defaultValue: '',
  );

  /// Google OAuth Web client ID (used by google_sign_in as serverClientId).
  static const googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: '',
  );

  /// Auth API base (`…/neondb/auth`). Strips a mistaken `/callback/google`
  /// suffix — that path belongs only in Google Cloud redirect URIs.
  static String get neonAuthUrl => _normalizeAuthBase(_neonAuthUrlRaw);

  static String get neonDataApiUrl => _neonDataApiUrlRaw.trim();

  /// Neon Function base URL for Stripe, bank connect/sync, and confirm.
  static String get neonFunctionUrl => _normalizeBase(_neonFunctionUrlRaw);

  static bool get isConfigured =>
      neonDataApiUrl.isNotEmpty && neonAuthUrl.isNotEmpty;

  static bool get isFunctionConfigured => neonFunctionUrl.isNotEmpty;

  static bool get isGoogleConfigured => googleClientId.isNotEmpty;

  static String _normalizeAuthBase(String raw) {
    var url = raw.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    const mistaken = '/callback/google';
    if (url.toLowerCase().endsWith(mistaken)) {
      url = url.substring(0, url.length - mistaken.length);
    }
    return url;
  }

  static String _normalizeBase(String raw) {
    var url = raw.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }
}
