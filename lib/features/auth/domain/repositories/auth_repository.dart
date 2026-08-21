import '../../../../core/shared/shared_exports.dart';
import '../../data/models/request_models/login_user/login_user.dart';
import '../entities/auth_entity.dart';

abstract interface class IAuthRepository {
  Future<Result<AuthEntity>> signinUser({required LoginUser loginUser});
}
