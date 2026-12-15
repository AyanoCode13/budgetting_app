/// Runtime config via `--dart-define`.
///
/// Example:
/// ```
/// flutter run \
///   --dart-define=NEON_DATA_API_URL=https://....apirest..../neondb/rest/v1 \
///   --dart-define=NEON_AUTH_URL=https://....neonauth..../neondb/auth \
///   --dart-define=GOOGLE_CLIENT_ID=xxxxx.apps.googleusercontent.com
/// ```
class Env {
  static const neonDataApiUrl = String.fromEnvironment(
    'NEON_DATA_API_URL',
    defaultValue: '',
  );

  static const neonAuthUrl = String.fromEnvironment(
    'NEON_AUTH_URL',
    defaultValue: '',
  );

  /// Google OAuth Web client ID (used by google_sign_in as serverClientId).
  static const googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: '',
  );

  static bool get isConfigured =>
      neonDataApiUrl.isNotEmpty && neonAuthUrl.isNotEmpty;

  static bool get isGoogleConfigured => googleClientId.isNotEmpty;
}
