import '../../../../core/shared/shared_exports.dart';
import '../entities/auth_entity.dart';
import '../entities/signin_params.dart';
import '../repositories/auth_repository.dart';

class SignInUsecase implements Usecase<SigninEntity, SignInParams> {
  final AuthRepository _repository;

  SignInUsecase({required AuthRepository repository}) : _repository = repository;

  @override
  Future<Either<Failure, SigninEntity>> call(SignInParams params) =>
      _repository.signInById(params);
}
