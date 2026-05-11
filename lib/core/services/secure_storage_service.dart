import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service to handle sensitive local data (biometric flags, secure tokens)
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService() : _storage = const FlutterSecureStorage();

  static const String _biometricEnabledKey = 'biometric_enabled';
  static const String _mfaEnabledKey = 'mfa_enabled';
  static const String _sessionTokenKey = 'session_token';

  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(key: _biometricEnabledKey, value: enabled.toString());
  }

  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(key: _biometricEnabledKey);
    return value == 'true';
  }

  Future<void> setMfaEnabled(bool enabled) async {
    await _storage.write(key: _mfaEnabledKey, value: enabled.toString());
  }

  Future<bool> isMfaEnabled() async {
    final value = await _storage.read(key: _mfaEnabledKey);
    return value == 'true';
  }

  Future<void> saveSessionToken(String token) async {
    await _storage.write(key: _sessionTokenKey, value: token);
  }

  Future<String?> getSessionToken() async {
    return await _storage.read(key: _sessionTokenKey);
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
