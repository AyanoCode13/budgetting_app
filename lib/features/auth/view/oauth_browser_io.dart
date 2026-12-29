import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import '../../../data/auth/auth_client.dart';

const _callbackPort = 8787;
const oauthCallbackURL = 'http://127.0.0.1:$_callbackPort/auth/callback';

const _oauthChannel = MethodChannel('budget_planner/oauth');

/// Opens a Custom Tab / system browser for Neon→Google OAuth and waits for the
/// callback on a local loopback HTTP server. When the callback arrives, the
/// native side brings Budget to the foreground so the user lands on Home
/// without manually switching apps.
Future<String?> openOAuthBrowser(String url) async {
  if (!Platform.isAndroid && !Platform.isIOS) return null;

  HttpServer? server;
  try {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, _callbackPort);
  } catch (_) {
    // Port busy — fall back to platform channel + deep link.
    return _openViaDeepLink(url);
  }

  final completer = Completer<String?>();
  late final StreamSubscription<HttpRequest> sub;
  sub = server.listen((request) async {
    final uri = request.uri;
    final oauthError = uri.queryParameters['error'];
    final verifier = uri.queryParameters['neon_auth_session_verifier'];
    request.response.headers.contentType = ContentType.html;
    if (oauthError != null && oauthError.isNotEmpty) {
      final message = _oauthErrorMessage(oauthError);
      request.response.write(_callbackHtml(
        title: 'Google sign-in failed',
        body: message,
        openApp: true,
      ));
      await request.response.close();
      unawaited(_bringToFront());
      if (!completer.isCompleted) {
        completer.completeError(AuthException(message));
      }
    } else if (verifier != null && verifier.isNotEmpty) {
      request.response.write(_callbackHtml(
        title: 'Signed in',
        body: 'Returning to Budget…',
        openApp: true,
      ));
      await request.response.close();
      unawaited(_bringToFront());
      if (!completer.isCompleted) completer.complete(verifier);
    } else {
      request.response.write(_callbackHtml(
        title: 'OAuth incomplete',
        body: 'OAuth callback missing verifier.',
        openApp: true,
      ));
      await request.response.close();
      unawaited(_bringToFront());
      if (!completer.isCompleted) completer.complete(null);
    }
  });

  try {
    final launched = await _launchExternal(url);
    if (!launched) {
      await sub.cancel();
      await server.close(force: true);
      return null;
    }

    final verifier = await completer.future.timeout(
      const Duration(minutes: 5),
      onTimeout: () => null,
    );
    // Ensure Budget is foreground once the Dart side resumes with a session.
    if (verifier != null && verifier.isNotEmpty) {
      await _bringToFront();
    }
    return verifier;
  } finally {
    await sub.cancel();
    await server.close(force: true);
  }
}

String _callbackHtml({
  required String title,
  required String body,
  required bool openApp,
}) {
  // Intent URL brings the launcher activity forward if bringToFront raced
  // behind the Custom Tab. Safe no-op when already in Budget.
  const intent = 'intent:#Intent;'
      'action=android.intent.action.MAIN;'
      'category=android.intent.category.LAUNCHER;'
      'package=com.budgeting.budget_planner;'
      'end';
  final openLink = openApp
      ? '<p><a href="$intent">Open Budget</a></p>'
          '<script>setTimeout(function(){location.href="$intent";},250);</script>'
      : '';
  return '<!DOCTYPE html><html><head>'
      '<meta name="viewport" content="width=device-width,initial-scale=1"/>'
      '<title>$title</title></head><body style="font-family:sans-serif;padding:24px">'
      '<p><strong>$title</strong></p><p>$body</p>$openLink</body></html>';
}

String _oauthErrorMessage(String code) {
  switch (code) {
    case 'account_not_linked':
      // Better Auth: email already exists in neon_auth without a Google
      // account link, and Managed Auth will not auto-link. Fix in Neon
      // Console → Auth → Users (delete that email), or sign in with the
      // original email/password method instead.
      return 'This Google email already has a Budget account that is not '
          'linked to Google. In Neon Console → Auth → Users, delete that '
          'user (or sign in with email/password). Then try Google again.';
    case 'signup_disabled':
      return 'Google sign-up is disabled on this Auth branch. '
          'Enable sign-up / use requestSignUp in Neon Auth settings.';
    default:
      return 'Google sign-in failed ($code).';
  }
}

Future<bool> _launchExternal(String url) async {
  try {
    final ok = await _oauthChannel.invokeMethod<bool>('launch', {'url': url});
    return ok == true;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

Future<void> _bringToFront() async {
  try {
    await _oauthChannel.invokeMethod<void>('bringToFront');
  } on MissingPluginException {
    // Ignore on platforms without the channel impl.
  } on PlatformException {
    // Best-effort.
  }
}

Future<String?> _openViaDeepLink(String url) async {
  try {
    final verifier = await _oauthChannel.invokeMethod<String>('open', {
      'url': url,
    });
    if (verifier == null || verifier.isEmpty) return null;
    await _bringToFront();
    return verifier;
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}
