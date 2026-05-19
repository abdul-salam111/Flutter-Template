import '../../error/failures.dart';
import 'app_exceptions.dart';

// ============================================================================
// MAPPER: AppException → Failure  (infrastructure → domain boundary)
// Lives here in the network/infrastructure layer — domain (failures.dart)
// must never import this file.  BaseRepository.execute() calls toFailure().
// ============================================================================

extension AppExceptionToFailure on AppException {
  Failure toFailure() => switch (this) {
        NoInternetException e          => NetworkFailure(e.message),
        RequestTimeoutException e      => TimeoutFailure(e.message),
        UnauthorizedException e        => UnauthorizedFailure(e.message),
        ForbiddenException e           => ForbiddenFailure(e.message),
        NotFoundException e            => NotFoundFailure(e.message),
        InvalidInputException e        => ValidationFailure(e.message),
        TooManyRequestsException e     => RateLimitFailure(e.message),
        BadRequestException e          => ValidationFailure(e.message),
        InternalServerErrorException e => ServerFailure(e.message, 500),
        ServiceUnavailableException e  => ServerFailure(e.message, 503),
        MethodNotAllowedException e    => ServerFailure(e.message, 405),
        FetchDataException e           => UnknownFailure(e.message),
        AppException e                 => UnknownFailure(e.message),
      };
}
