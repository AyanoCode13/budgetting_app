/// Opens [url] for the Neon/Google OAuth redirect (web only).
void navigateToOAuthUrl(String url) {
  throw UnsupportedError('OAuth redirect navigation is only available on web.');
}
