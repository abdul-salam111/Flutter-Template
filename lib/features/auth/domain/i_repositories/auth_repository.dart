import '../../../../../app_exports.dart';

abstract interface class IAuthRepository {
  Future<Either<Failure, SigninEntity>> signInById({
    required LoginUserById loginUserById,
  });
}
