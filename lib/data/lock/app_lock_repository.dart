import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local-only app lock settings. PIN hash lives in secure storage.
class AppLockRepository {
  AppLockRepository({
    required SharedPreferences prefs,
    FlutterSecureStorage? secureStorage,
  })  : _prefs = prefs,
        _secure = secureStorage ?? const FlutterSecureStorage();

  static const _enabledKey = 'app_lock_enabled';
  static const _biometricKey = 'app_lock_biometric_enabled';
  static const _pinHashKey = 'app_lock_pin_hash';
  static const _pinSaltKey = 'app_lock_pin_salt';

  final SharedPreferences _prefs;
  final FlutterSecureStorage _secure;

  bool isEnabled() => _prefs.getBool(_enabledKey) ?? false;

  Future<void> setEnabled(bool value) => _prefs.setBool(_enabledKey, value);

  bool isBiometricEnabled() => _prefs.getBool(_biometricKey) ?? true;

  Future<void> setBiometricEnabled(bool value) =>
      _prefs.setBool(_biometricKey, value);

  Future<bool> hasPin() async {
    final hash = await _secure.read(key: _pinHashKey);
    return hash != null && hash.isNotEmpty;
  }

  Future<void> setPin(String pin) async {
    final saltBytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    final salt = base64Encode(saltBytes);
    final hash = _hashPin(pin, salt);
    await _secure.write(key: _pinSaltKey, value: salt);
    await _secure.write(key: _pinHashKey, value: hash);
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _secure.read(key: _pinSaltKey);
    final expected = await _secure.read(key: _pinHashKey);
    if (salt == null || expected == null) return false;
    return _hashPin(pin, salt) == expected;
  }

  Future<void> clearPin() async {
    await _secure.delete(key: _pinHashKey);
    await _secure.delete(key: _pinSaltKey);
  }

  Future<void> disable() async {
    await setEnabled(false);
    await clearPin();
  }

  String _hashPin(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }
}
