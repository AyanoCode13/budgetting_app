import 'package:web/web.dart' as web;

/// Full-page navigate to Neon Managed Auth / Google OAuth.
void navigateToOAuthUrl(String url) {
  web.window.location.assign(url);
}
