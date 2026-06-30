import 'package:equatable/equatable.dart';

/// Base failure type for repository and service errors.
sealed class AppFailure extends Equatable {
  const AppFailure(this.message);

  final String message;

  @override
  String toString() => message;

  @override
  List<Object?> get props => [message];
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure([super.message = 'Network error occurred']);
}

final class TimeoutFailure extends AppFailure {
  const TimeoutFailure([super.message = 'Request timed out']);
}

final class NoInternetFailure extends AppFailure {
  const NoInternetFailure([super.message = 'No internet connection']);
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure([super.message = 'Unauthorized']);
}

final class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure([super.message = 'Access forbidden']);
}

final class ServerFailure extends AppFailure {
  const ServerFailure([super.message = 'Server error occurred']);
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message);
}

final class CacheFailure extends AppFailure {
  const CacheFailure([super.message = 'Cache error occurred']);
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure([super.message = 'Something went wrong']);
}
