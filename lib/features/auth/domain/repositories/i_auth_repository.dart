import '../../auth_exports.dart';

abstract interface class IAuthRepository {
  Future<Either<AppException, UserSession>> signinUserById({
    required LoginUserById loginUserById,
  });
}
