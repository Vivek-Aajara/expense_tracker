import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../storage/secure_storage_service.dart';

class DioClient {
  static final DioClient instance = DioClient._();
  late final Dio dio;

  // Automatically adapts baseUrl based on the running platform:
  // - Android Emulator: http://10.0.2.2:8000/api/
  // - Windows, Web, macOS, iOS Simulator: http://127.0.0.1:8000/api/
  // - Override with: flutter run --dart-define=API_URL=http://your-server/api/
  static String get baseUrl {
    const configured = String.fromEnvironment('API_URL');
    if (configured.isNotEmpty) return configured;
    if (kIsWeb) return 'http://127.0.0.1:8000/api/';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:8000/api/';
      default:
        return 'http://127.0.0.1:8000/api/';
    }
  }

  Function()? onUnauthenticated;

  DioClient._() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _setupInterceptors();
  }

  void _setupInterceptors() {
    dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorageService.instance.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {
            // Avoid infinite loop if refresh token request itself fails
            if (error.requestOptions.path.contains('auth/token/refresh')) {
              await _handleLogout();
              return handler.next(error);
            }

            final refreshToken =
                await SecureStorageService.instance.getRefreshToken();

            if (refreshToken != null && refreshToken.isNotEmpty) {
              try {
                final refreshDio = Dio(BaseOptions(baseUrl: baseUrl));
                final response = await refreshDio.post(
                  'auth/token/refresh/',
                  data: {'refresh': refreshToken},
                );

                if (response.statusCode == 200 && response.data != null) {
                  final newAccessToken = response.data['access'] as String;
                  await SecureStorageService.instance
                      .saveAccessToken(newAccessToken);

                  // Retry failed request with new token
                  final retryOptions = error.requestOptions;
                  retryOptions.headers['Authorization'] =
                      'Bearer $newAccessToken';

                  final clonedResponse = await dio.fetch(retryOptions);
                  return handler.resolve(clonedResponse);
                }
              } catch (e) {
                debugPrint('Token refresh failed: $e');
              }
            }

            await _handleLogout();
          }

          return handler.next(error);
        },
      ),
    );
  }

  Future<void> _handleLogout() async {
    await SecureStorageService.instance.clearAll();
    if (onUnauthenticated != null) {
      onUnauthenticated!();
    }
  }
}
