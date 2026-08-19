import '../../../../core/networks/networks_exports.dart';
import '../../../../core/shared/shared_exports.dart';
import '../../data/models/request_models/login_user/login_user.dart';
import '../../data/models/response_models/user_data_model/user_model.dart';
import '../repositories/signin_repository.dart';

class SigninUsecase implements Usecase<UserModel, LoginUser> {
  final ISigninRepository repository;

  SigninUsecase({required this.repository});

  @override
  Future<Either<AppException, UserModel>> call(LoginUser loginUserById) {
    return repository.signinUser(loginUser: loginUserById);
  }
}
