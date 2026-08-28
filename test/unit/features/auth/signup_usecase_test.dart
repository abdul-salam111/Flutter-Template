import 'package:flutter_template/core/shared/domain/failures/failure.dart';
import 'package:flutter_template/features/auth/domain/entities/auth_entity.dart';
import 'package:flutter_template/features/auth/domain/entities/signin_params.dart';
import 'package:flutter_template/features/auth/domain/entities/signup_params.dart';
import 'package:flutter_template/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_template/features/auth/domain/usecases/signup_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeAuthRepository implements IAuthRepository {
  _FakeAuthRepository({this.signupResult});

  final Either<Failure, SigninEntity>? signupResult;
  SignupParams? lastSignupParams;

  @override
  Future<Either<Failure, SigninEntity>> signInById(SignInParams params) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, SigninEntity>> signup(SignupParams params) async {
    lastSignupParams = params;
    return signupResult!;
  }
}

void main() {
  group('SignupUsecase', () {
    test('forwards params to the repository and returns its success result', () async {
      const entity = SigninEntity(accessToken: 'token');
      final repository = _FakeAuthRepository(signupResult: const Right(entity));
      final usecase = SignupUsecase(repository: repository);

      const params = SignupParams(name: 'name', email: 'e@e.com', password: 'pass');
      final result = await usecase(params);

      expect(result, const Right<Failure, SigninEntity>(entity));
      expect(repository.lastSignupParams, params);
    });

    test('propagates a Failure from the repository unchanged', () async {
      const failure = ServerFailure('boom');
      final repository = _FakeAuthRepository(signupResult: const Left(failure));
      final usecase = SignupUsecase(repository: repository);

      final result = await usecase(
        const SignupParams(name: 'name', email: 'e@e.com', password: 'pass'),
      );

      expect(result, const Left<Failure, SigninEntity>(failure));
    });
  });
}
