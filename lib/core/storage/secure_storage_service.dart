import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  SecureStorageService._();
  static final SecureStorageService instance = SecureStorageService._();

  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(),
  );

  static const _keyAccess = 'jwt_access_token';
  static const _keyRefresh = 'jwt_refresh_token';
  static const _keyUser = 'auth_username';
  static const _keyEmail = 'auth_email';

  Future<void> saveTokens({required String access, required String refresh}) async {
    await _storage.write(key: _keyAccess, value: access);
    await _storage.write(key: _keyRefresh, value: refresh);
  }

  Future<void> saveAccessToken(String access) async {
    await _storage.write(key: _keyAccess, value: access);
  }

  Future<String?> getAccessToken() async {
    return await _storage.read(key: _keyAccess);
  }

  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _keyRefresh);
  }

  Future<void> saveUser({required String username, required String email}) async {
    await _storage.write(key: _keyUser, value: username);
    await _storage.write(key: _keyEmail, value: email);
  }

  Future<String?> getUsername() async {
    return await _storage.read(key: _keyUser);
  }

  Future<String?> getEmail() async {
    return await _storage.read(key: _keyEmail);
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
