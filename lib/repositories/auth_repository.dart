import 'package:dio/dio.dart';

import '../core/network/dio_client.dart';
import '../core/storage/secure_storage_service.dart';

class AuthRepository {
  AuthRepository({Dio? client}) : _client = client ?? DioClient.instance.dio;
  final Dio _client;

  Future<void> login(
      {required String username, required String password}) async {
    final response = await _client.post('auth/token/',
        data: {'username': username, 'password': password});
    final data = response.data as Map<String, dynamic>;
    await SecureStorageService.instance.saveTokens(
        access: data['access'] as String, refresh: data['refresh'] as String);
    final existingEmail = await SecureStorageService.instance.getEmail();
    final existingUser = await SecureStorageService.instance.getUsername();
    final resolvedEmail = (existingUser == username &&
            existingEmail != null &&
            existingEmail.isNotEmpty &&
            !existingEmail.endsWith('@ledgerly.app'))
        ? existingEmail
        : '$username@paisio.app';
    await SecureStorageService.instance
        .saveUser(username: username, email: resolvedEmail);
  }

  Future<void> register(
      {required String username,
      required String email,
      required String password}) async {
    await _client.post('auth/register/',
        data: {'username': username, 'email': email, 'password': password});
    await SecureStorageService.instance
        .saveUser(username: username, email: email);
    await login(username: username, password: password);
  }

  Future<void> logout() => SecureStorageService.instance.clearAll();
}
