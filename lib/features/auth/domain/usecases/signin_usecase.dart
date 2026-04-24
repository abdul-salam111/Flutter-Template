import '../../../../app_exports.dart';

class SignInUsecase implements Usecase<SigninEntity, LoginUserById> {
  final AuthRepository repository;

  SignInUsecase({required this.repository});

  @override
  Future<Either<Failure, SigninEntity>> call(LoginUserById params) {
    return repository.signInById(loginUserById: params);
  }
}
