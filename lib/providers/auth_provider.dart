import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/network/dio_client.dart';
import '../core/storage/secure_storage_service.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthRepository? repository})
      : _repository = repository ?? AuthRepository() {
    DioClient.instance.onUnauthenticated = logout;
    checkAuthStatus();
  }

  final AuthRepository _repository;
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _restoringSession = true;
  bool _isAuthenticated = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get restoringSession => _restoringSession;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();
    final token = await SecureStorageService.instance.getAccessToken();
    final username = await SecureStorageService.instance.getUsername();
    final email = await SecureStorageService.instance.getEmail();
    _isAuthenticated = token != null && token.isNotEmpty;
    // Only update synthetic profile addresses from earlier releases.
    final cleanEmail =
        email == '$username@ledgerly.app' || email == '$username@paisio.app'
            ? '$username@paiso.app'
            : (email ?? '');
    _currentUser = _isAuthenticated
        ? UserModel(username: username ?? '', email: cleanEmail)
        : null;
    _restoringSession = false;
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login({required String username, required String password}) =>
      _authenticate(
          () => _repository.login(username: username, password: password));
  Future<bool> register(
          {required String username,
          required String email,
          required String password}) =>
      _authenticate(() => _repository.register(
          username: username, email: email, password: password));

  Future<bool> _authenticate(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      await checkAuthStatus();
      return true;
    } on DioException catch (error) {
      final data = error.response?.data;
      if (data is Map) {
        if (data['detail'] != null) {
          _errorMessage = data['detail'].toString();
        } else if (data['error'] is Map && data['error']['message'] != null) {
          _errorMessage = data['error']['message'].toString();
        } else if (data['non_field_errors'] is List) {
          _errorMessage = (data['non_field_errors'] as List).join(' ');
        } else if (data['username'] is List) {
          _errorMessage = (data['username'] as List).join(' ');
        } else if (data['password'] is List) {
          _errorMessage = (data['password'] as List).join(' ');
        } else {
          _errorMessage = data.values.firstOrNull?.toString() ??
              'Authentication failed. Please check your credentials.';
        }
      } else {
        _errorMessage =
            'Could not reach the Paiso service at ${DioClient.instance.baseUrl}. Check the address in Settings and confirm that the API is running.';
      }
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    await _repository.logout();
    _currentUser = null;
    _isAuthenticated = false;
    _isLoading = false;
    notifyListeners();
  }
}
