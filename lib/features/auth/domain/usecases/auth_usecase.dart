import '../../../../core/shared/shared_exports.dart';
import '../../data/models/request_models/login_user/login_user.dart';
import '../../data/models/response_models/user_data_model/user_model.dart';
import '../repositories/auth_repository.dart';

class AuthUsecase implements Usecase<UserModel, LoginUser> {
  final IAuthRepository repository;

  AuthUsecase({required this.repository});

  @override
  Future<Result<UserModel>> call(LoginUser loginUserById) {
    return repository.signinUser(loginUser: loginUserById);
  }
}
