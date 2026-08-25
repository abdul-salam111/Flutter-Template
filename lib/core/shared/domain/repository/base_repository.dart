import 'package:flutter/foundation.dart';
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
      // Raw exception text (stack internals, plugin error text) is kept for
      // debugging only — UnknownFailure.message is always the generic,
      // user-safe string. See UnknownFailure.debugMessage.
      if (kDebugMode) debugPrint('BaseRepository.execute() caught: $e');
      return Left(UnknownFailure(e.toString()));
    }
  }
}
