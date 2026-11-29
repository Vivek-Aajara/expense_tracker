import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  Future<void> saveTokens(
      {required String access, required String refresh}) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyAccess, access);
      await prefs.setString(_keyRefresh, refresh);
      return;
    }
    await _storage.write(key: _keyAccess, value: access);
    await _storage.write(key: _keyRefresh, value: refresh);
  }

  Future<void> saveAccessToken(String access) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyAccess, access);
      return;
    }
    await _storage.write(key: _keyAccess, value: access);
  }

  Future<String?> getAccessToken() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyAccess);
    }
    return await _storage.read(key: _keyAccess);
  }

  Future<String?> getRefreshToken() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyRefresh);
    }
    return await _storage.read(key: _keyRefresh);
  }

  Future<void> saveUser(
      {required String username, required String email}) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUser, username);
      await prefs.setString(_keyEmail, email);
      return;
    }
    await _storage.write(key: _keyUser, value: username);
    await _storage.write(key: _keyEmail, value: email);
  }

  Future<String?> getUsername() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyUser);
    }
    return await _storage.read(key: _keyUser);
  }

  Future<String?> getEmail() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyEmail);
    }
    return await _storage.read(key: _keyEmail);
  }

  Future<void> clearAll() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyAccess);
      await prefs.remove(_keyRefresh);
      await prefs.remove(_keyUser);
      await prefs.remove(_keyEmail);
      return;
    }
    await _storage.deleteAll();
  }
}
