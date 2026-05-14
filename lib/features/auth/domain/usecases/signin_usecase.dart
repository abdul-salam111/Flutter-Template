import '../../../../core/shared/shared_exports.dart';
import '../repositories/auth_repository.dart';
import '../entities/auth_entity.dart';
import '../../data/models/request_models/login_user_by_id/login_user_by_id.dart';

class SignInUsecase implements Usecase<SigninEntity, LoginUserById> {
  final AuthRepository repository;

  SignInUsecase({required this.repository});

  @override
  Future<Either<Failure, SigninEntity>> call(LoginUserById params) {
    return repository.signInById(loginUserById: params);
  }
}
