// ============================================================================
// DOMAIN-LEVEL FAILURE HIERARCHY
// Pure domain — no imports from infrastructure allowed here.
// Exception → Failure mapping lives in core/networks/exceptions/exception_mapper.dart
// ============================================================================

sealed class Failure {
  final String message;
  const Failure(this.message);

  @override
  String toString() => message;
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection']);
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'Request timed out']);
}

final class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure([super.message = 'Server error', this.statusCode]);
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Unauthorized']);
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.message = 'Access forbidden']);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Resource not found']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Invalid input']);
}

final class RateLimitFailure extends Failure {
  const RateLimitFailure([super.message = 'Too many requests']);
}

final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Cache error']);
}

final class UnknownFailure extends Failure {
  /// Raw diagnostic detail (e.g. `e.toString()`) — for logging only.
  /// Never shown to the user; [message] always stays the generic text below.
  final String? debugMessage;

  const UnknownFailure([this.debugMessage])
      : super('An unexpected error occurred. Please try again.');
}

