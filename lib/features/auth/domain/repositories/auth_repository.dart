import '../../../../core/shared/shared_exports.dart';
import '../entities/auth_entity.dart';
import '../../data/models/request_models/login_user_by_id/login_user_by_id.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, SigninEntity>> signInById({
    required LoginUserById loginUserById,
  });
}
