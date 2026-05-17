import '../../../../core/shared/shared_exports.dart';
import '../entities/auth_entity.dart';
import '../entities/signin_params.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, SigninEntity>> signInById(SignInParams params);
}
