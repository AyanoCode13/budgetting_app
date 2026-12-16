// ignore_for_file: avoid_print
/// Smoke-test Neon email auth the same way the Flutter AuthClient does.
///
/// Run:
///   dart run --dart-define-from-file=tool/dart_defines.json tool/auth_smoke.dart
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  var authUrl = const String.fromEnvironment('NEON_AUTH_URL');
  var dataUrl = const String.fromEnvironment('NEON_DATA_API_URL');
  if (authUrl.isEmpty || dataUrl.isEmpty) {
    final definesFile = File('tool/dart_defines.json');
    if (definesFile.existsSync()) {
      final map = jsonDecode(definesFile.readAsStringSync()) as Map<String, dynamic>;
      authUrl = (map['NEON_AUTH_URL'] as String?) ?? '';
      dataUrl = (map['NEON_DATA_API_URL'] as String?) ?? '';
    }
  }
  if (authUrl.isEmpty || dataUrl.isEmpty) {
    stderr.writeln('Missing NEON_AUTH_URL / NEON_DATA_API_URL.');
    exitCode = 1;
    return;
  }

  final email =
      'smoke_${DateTime.now().millisecondsSinceEpoch}@example.com';
  const password = 'TestPass123!';
  const name = 'Smoke Tester';
  final client = HttpClient();

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    String? cookie,
  }) async {
    final req = await client.postUrl(Uri.parse('$authUrl$path'));
    req.headers.set('Content-Type', 'application/json');
    req.headers.set('Accept', 'application/json');
    req.headers.set('Origin', 'http://localhost');
    if (cookie != null) req.headers.set('Cookie', cookie);
    req.add(utf8.encode(jsonEncode(body)));
    final res = await req.close();
    final text = await res.transform(utf8.decoder).join();
    final setCookie = res.headers['set-cookie']?.join('\n');
    final jwt = res.headers.value('set-auth-jwt');
    return {
      'status': res.statusCode,
      'body': text.isEmpty ? null : jsonDecode(text),
      'setCookie': setCookie,
      'jwt': jwt,
    };
  }

  Future<Map<String, dynamic>> get(
    String path, {
    required String cookie,
  }) async {
    final req = await client.getUrl(Uri.parse('$authUrl$path'));
    req.headers.set('Accept', 'application/json');
    req.headers.set('Origin', 'http://localhost');
    req.headers.set('Cookie', cookie);
    final res = await req.close();
    final text = await res.transform(utf8.decoder).join();
    return {
      'status': res.statusCode,
      'body': text.isEmpty || text == 'null' ? null : jsonDecode(text),
      'jwt': res.headers.value('set-auth-jwt'),
      'setCookie': res.headers['set-cookie']?.join('\n'),
    };
  }

  String? cookieFrom(String? setCookie) {
    if (setCookie == null) return null;
    final match = RegExp(
      r'(?:__Secure-)?(?:neon-auth\.session_token|better-auth\.session_token)=([^;]+)',
    ).firstMatch(setCookie);
    if (match == null) return null;
    final token = Uri.decodeComponent(match.group(1)!);
    return '__Secure-neon-auth.session_token=$token';
  }

  print('Auth URL: $authUrl');
  print('Registering $email ...');
  final signup = await post('/sign-up/email', {
    'email': email,
    'password': password,
    'name': name,
  });
  print('REGISTER status=${signup['status']}');
  if (signup['status'] != 200) {
    print(signup['body']);
    exitCode = 1;
    return;
  }
  var cookie = cookieFrom(signup['setCookie'] as String?);
  final signupBody = signup['body'] as Map<String, dynamic>;
  print('REGISTER user=${signupBody['user']?['email']}');

  print('Fetching JWT via /get-session ...');
  var session = await get('/get-session', cookie: cookie!);
  print(
    'SESSION status=${session['status']} jwt=${session['jwt'] != null}',
  );
  if (session['jwt'] == null) {
    stderr.writeln('No set-auth-jwt on get-session');
    exitCode = 1;
    return;
  }

  // Optional profile insert like the app seed step.
  print('Inserting profile via Data API ...');
  final userId = signupBody['user']['id'] as String;
  final jwt = session['jwt'] as String;
  final dataReq = await client.postUrl(Uri.parse('$dataUrl/profiles'));
  dataReq.headers.set('Content-Type', 'application/json');
  dataReq.headers.set('Accept', 'application/json');
  dataReq.headers.set('Authorization', 'Bearer $jwt');
  dataReq.headers.set('Prefer', 'return=representation');
  dataReq.add(
    utf8.encode(
      jsonEncode({
        'id': userId,
        'display_name': name,
        'categories_seeded': false,
      }),
    ),
  );
  final dataRes = await dataReq.close();
  final dataText = await dataRes.transform(utf8.decoder).join();
  print('PROFILE status=${dataRes.statusCode} body=${dataText.length > 120 ? dataText.substring(0, 120) : dataText}');

  print('Signing out ...');
  final signOut = await post('/sign-out', {}, cookie: cookie);
  print('SIGNOUT status=${signOut['status']} body=${signOut['body']}');

  print('Signing in ...');
  final signIn = await post('/sign-in/email', {
    'email': email,
    'password': password,
  });
  print('LOGIN status=${signIn['status']}');
  if (signIn['status'] != 200) {
    print(signIn['body']);
    exitCode = 1;
    return;
  }
  cookie = cookieFrom(signIn['setCookie'] as String?);
  session = await get('/get-session', cookie: cookie!);
  print(
    'LOGIN session jwt=${session['jwt'] != null} user=${(signIn['body'] as Map)['user']?['email']}',
  );

  print('Google idToken path without token (expect redirect payload) ...');
  final social = await post('/sign-in/social', {
    'provider': 'google',
    'disableRedirect': true,
    'requestSignUp': true,
  });
  print('GOOGLE status=${social['status']} body=${social['body']}');
  print('OK: email register + login succeeded.');
  client.close(force: true);
}
