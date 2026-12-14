/// Runtime config via `--dart-define`.
///
/// Example:
/// ```
/// flutter run \
///   --dart-define=NEON_DATA_API_URL=https://....apirest..../neondb/rest/v1 \
///   --dart-define=NEON_AUTH_URL=https://....neonauth..../neondb/auth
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

  static bool get isConfigured =>
      neonDataApiUrl.isNotEmpty && neonAuthUrl.isNotEmpty;
}
