class AppException implements Exception {
  final String message;
  const AppException([this.message = 'An unexpected error occurred']);

  @override
  String toString() => message;
}

class NoInternetException extends AppException {
  const NoInternetException([super.message = 'No internet connection']);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Unauthorized request']);
}

class RequestTimeoutException extends AppException {
  const RequestTimeoutException([super.message = 'Request timed out']);
}

class FetchDataException extends AppException {
  const FetchDataException([super.message = 'Error fetching data']);
}

class BadRequestException extends AppException {
  const BadRequestException([super.message = 'Invalid request']);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Resource not found']);
}

class InternalServerErrorException extends AppException {
  const InternalServerErrorException([super.message = 'Internal server error']);
}

class ServiceUnavailableException extends AppException {
  const ServiceUnavailableException([super.message = 'Service unavailable']);
}

class InvalidInputException extends AppException {
  const InvalidInputException([super.message = 'Invalid input']);
}

class ForbiddenException extends AppException {
  const ForbiddenException([super.message = 'Access forbidden']);
}

class TooManyRequestsException extends AppException {
  const TooManyRequestsException([super.message = 'Too many requests']);
}

class MethodNotAllowedException extends AppException {
  const MethodNotAllowedException([super.message = 'Method not allowed']);
}
