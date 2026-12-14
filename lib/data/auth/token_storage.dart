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

  Future<void> saveSession({
    required String jwt,
    required String sessionToken,
    required String userId,
    required String email,
    String? name,
  }) async {
    await Future.wait([
      _storage.write(key: _jwtKey, value: jwt),
      _storage.write(key: _sessionKey, value: sessionToken),
      _storage.write(key: _userIdKey, value: userId),
      _storage.write(key: _userEmailKey, value: email),
      _storage.write(key: _userNameKey, value: name),
    ]);
  }

  Future<void> saveJwt(String jwt) => _storage.write(key: _jwtKey, value: jwt);

  Future<String?> readJwt() => _storage.read(key: _jwtKey);

  Future<String?> readSessionToken() => _storage.read(key: _sessionKey);

  Future<String?> readUserId() => _storage.read(key: _userIdKey);

  Future<String?> readUserEmail() => _storage.read(key: _userEmailKey);

  Future<String?> readUserName() => _storage.read(key: _userNameKey);

  Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: _jwtKey),
      _storage.delete(key: _sessionKey),
      _storage.delete(key: _userIdKey),
      _storage.delete(key: _userEmailKey),
      _storage.delete(key: _userNameKey),
    ]);
  }
}
