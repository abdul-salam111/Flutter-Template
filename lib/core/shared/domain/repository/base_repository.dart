import 'package:fpdart/fpdart.dart';
import '../../../error/failures.dart';
import '../../../networks/exceptions/app_exceptions.dart';
import '../../../networks/exceptions/exception_mapper.dart';

abstract class BaseRepository {
  /// Executes a data layer call and maps any exception to a domain [Failure].
  Future<Either<Failure, T>> execute<T>({
    required Future<T> Function() call,
  }) async {
    try {
      final result = await call();
      return Right(result);
    } on AppException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
