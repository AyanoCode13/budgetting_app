import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _jwtKey = 'neon_jwt';
  static const _sessionKey = 'neon_session_token';
  static const _userIdKey = 'neon_user_id';
  static const _userEmailKey = 'neon_user_email';
  static const _userNameKey = 'neon_user_name';

  final FlutterSecureStorage _storage;

  /// Process-lifetime mirrors so Data API requests right after login do not
  /// race encrypted-storage reads on Android.
  String? _jwtMemory;
  String? _sessionMemory;

  Future<void> saveSession({
    required String jwt,
    required String sessionToken,
    required String userId,
    required String email,
    String? name,
  }) async {
    _jwtMemory = jwt;
    _sessionMemory = sessionToken;
    await Future.wait([
      _storage.write(key: _jwtKey, value: jwt),
      _storage.write(key: _sessionKey, value: sessionToken),
      _storage.write(key: _userIdKey, value: userId),
      _storage.write(key: _userEmailKey, value: email),
      _storage.write(key: _userNameKey, value: name),
    ]);
  }

  Future<void> saveJwt(String jwt) async {
    _jwtMemory = jwt;
    await _storage.write(key: _jwtKey, value: jwt);
  }

  Future<String?> readJwt() async {
    if (_jwtMemory != null && _jwtMemory!.isNotEmpty) return _jwtMemory;
    final stored = await _storage.read(key: _jwtKey);
    _jwtMemory = stored;
    return stored;
  }

  Future<String?> readSessionToken() async {
    if (_sessionMemory != null && _sessionMemory!.isNotEmpty) {
      return _sessionMemory;
    }
    final stored = await _storage.read(key: _sessionKey);
    _sessionMemory = stored;
    return stored;
  }

  Future<String?> readUserId() => _storage.read(key: _userIdKey);

  Future<String?> readUserEmail() => _storage.read(key: _userEmailKey);

  Future<String?> readUserName() => _storage.read(key: _userNameKey);

  Future<void> clear() async {
    _jwtMemory = null;
    _sessionMemory = null;
    await Future.wait([
      _storage.delete(key: _jwtKey),
      _storage.delete(key: _sessionKey),
      _storage.delete(key: _userIdKey),
      _storage.delete(key: _userEmailKey),
      _storage.delete(key: _userNameKey),
    ]);
  }
}
