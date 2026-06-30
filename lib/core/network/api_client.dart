import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../constants/app_constants.dart';
import '../providers/storage_providers.dart';
import '../services/storage_service.dart';
import 'error_handler.dart';
import 'failures.dart';

/// Logs HTTP requests and responses in debug mode.
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('→ ${options.method} ${options.uri}');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('← ${response.statusCode} ${response.requestOptions.uri}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('✕ ${err.requestOptions.uri}: ${err.message}');
    }
    handler.next(err);
  }
}

/// Attaches auth token to outgoing requests.
class TokenInterceptor extends Interceptor {
  TokenInterceptor(this._storage);

  final StorageService _storage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.getSecureString(AppConstants.tokenKey);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

/// Handles 401 responses and token refresh.
class RefreshTokenInterceptor extends Interceptor {
  RefreshTokenInterceptor(this._storage, this._dio, {this.onLogout});

  final StorageService _storage;
  final Dio _dio;
  final VoidCallback? onLogout;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    final refreshToken =
        await _storage.getSecureString(AppConstants.refreshTokenKey);
    if (refreshToken == null) {
      onLogout?.call();
      return handler.next(err);
    }

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );
      final newToken = response.data?['token'] as String?;
      if (newToken != null) {
        await _storage.setSecureString(AppConstants.tokenKey, newToken);
        err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
        final retry = await _dio.fetch<dynamic>(err.requestOptions);
        return handler.resolve(retry);
      }
    } catch (_) {
      await _storage.deleteSecureString(AppConstants.tokenKey);
      await _storage.deleteSecureString(AppConstants.refreshTokenKey);
      onLogout?.call();
    }

    handler.next(err);
  }
}

/// Retries failed requests with exponential backoff.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({this.maxRetries = 3});

  final int maxRetries;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final shouldRetry = err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError;

    if (!shouldRetry) return handler.next(err);

    final retryCount = err.requestOptions.extra['retry_count'] as int? ?? 0;
    if (retryCount >= maxRetries) return handler.next(err);

    err.requestOptions.extra['retry_count'] = retryCount + 1;
    await Future<void>.delayed(Duration(milliseconds: 500 * (retryCount + 1)));

    try {
      final dio = err.requestOptions.extra['dio'] as Dio?;
      if (dio == null) return handler.next(err);
      final response = await dio.fetch<dynamic>(err.requestOptions);
      handler.resolve(response);
    } catch (e) {
      handler.next(err);
    }
  }
}

/// Central HTTP client configured with interceptors.
class ApiClient {
  ApiClient(this._config, this._storage, {VoidCallback? onLogout}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: _config.baseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    if (_config.enableLogging) {
      _dio.interceptors.add(LoggingInterceptor());
    }
    _dio.interceptors.add(TokenInterceptor(_storage));
    _dio.interceptors.add(RefreshTokenInterceptor(_storage, _dio, onLogout: onLogout));
    _dio.interceptors.add(RetryInterceptor());
  }

  final AppConfig _config;
  final StorageService _storage;
  late final Dio _dio;

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<T>(path, queryParameters: queryParameters);
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
      );
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Response<T>> put<T>(String path, {dynamic data}) async {
    try {
      return await _dio.put<T>(path, data: data);
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }

  Future<Response<T>> delete<T>(String path) async {
    try {
      return await _dio.delete<T>(path);
    } catch (e) {
      throw ErrorHandler.handle(e);
    }
  }
}

final appConfigProvider = Provider<AppConfig>((ref) => const AppConfig());

final forceLogoutProvider = StateProvider<bool>((ref) => false);

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    ref.watch(appConfigProvider),
    ref.watch(storageServiceProvider),
    onLogout: () => ref.read(forceLogoutProvider.notifier).state = true,
  );
});

final dioProvider = Provider<Dio>((ref) => ref.watch(apiClientProvider).dio);
