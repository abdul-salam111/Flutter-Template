import 'package:fpdart/fpdart.dart';
import '../../../../core/shared/shared_exports.dart';
import '../../auth_exports.dart';

class SigninUsecase implements Usecase<UserSession, LoginUserById> {
  final IAuthRepository repository;

  SigninUsecase({required this.repository});

  @override
  Future<Either<Failure, UserSession>> call(LoginUserById loginUserById) {
    return repository.signinUserById(loginUserById: loginUserById);
  }
}
