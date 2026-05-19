import '../../auth_exports.dart';

abstract interface class IAuthRepository {
  Future<Either<AppException, UserToken>> signinUserById({
    required LoginUserById loginUserById,
  });
}
