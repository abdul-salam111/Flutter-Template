import '../../../../app_exports.dart';

class SignInUsecase implements Usecase<SigninEntity, LoginUserById> {
  final IAuthRepository repository;

  SignInUsecase({required this.repository});

  @override
  Future<Either<Failure, SigninEntity>> call(LoginUserById params) {
    return repository.signInById(loginUserById: params);
  }
}
