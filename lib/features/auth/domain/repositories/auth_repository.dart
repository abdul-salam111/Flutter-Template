import '../../../../app_exports.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, SigninEntity>> signInById({
    required LoginUserById loginUserById,
  });
}
