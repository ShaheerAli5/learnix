import 'package:dio/dio.dart';

import 'failures.dart';

/// Maps [DioException] and other errors to [AppFailure].
class ErrorHandler {
  const ErrorHandler._();

  static AppFailure handle(dynamic error) {
    if (error is DioException) {
      return _handleDioError(error);
    }
    if (error is AppFailure) return error;
    return UnknownFailure(error.toString());
  }

  static AppFailure _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutFailure();
      case DioExceptionType.connectionError:
        return const NoInternetFailure();
      case DioExceptionType.badResponse:
        return _handleStatusCode(error.response?.statusCode, error);
      case DioExceptionType.cancel:
        return const UnknownFailure('Request cancelled');
      default:
        return NetworkFailure(error.message ?? 'Network error');
    }
  }

  static AppFailure _handleStatusCode(int? code, DioException error) {
    final message = _extractMessage(error.response?.data);
    if (code == 401) return UnauthorizedFailure(message);
    if (code == 403) return ForbiddenFailure(message);
    if (code == 422) return ValidationFailure(message);
    if (code != null && code >= 500) return ServerFailure(message);
    return NetworkFailure(message);
  }

  static String _extractMessage(dynamic data) {
    if (data is Map) {
      if (data['message'] is String) {
        return data['message'] as String;
      }
      if (data['errors'] is List && (data['errors'] as List).isNotEmpty) {
        final firstError = (data['errors'] as List).first;
        if (firstError is Map && firstError['message'] is String) {
          return firstError['message'] as String;
        }
        return firstError.toString();
      }
    }
    return 'Something went wrong. Please try again.';
  }
}
