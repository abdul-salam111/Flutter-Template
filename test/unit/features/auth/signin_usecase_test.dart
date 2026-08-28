import 'package:flutter_template/core/shared/domain/failures/failure.dart';
import 'package:flutter_template/features/auth/domain/entities/auth_entity.dart';
import 'package:flutter_template/features/auth/domain/entities/signin_params.dart';
import 'package:flutter_template/features/auth/domain/entities/signup_params.dart';
import 'package:flutter_template/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_template/features/auth/domain/usecases/signin_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeAuthRepository implements IAuthRepository {
  _FakeAuthRepository({this.signInResult});

  final Either<Failure, SigninEntity>? signInResult;
  SignInParams? lastSignInParams;

  @override
  Future<Either<Failure, SigninEntity>> signInById(SignInParams params) async {
    lastSignInParams = params;
    return signInResult!;
  }

  @override
  Future<Either<Failure, SigninEntity>> signup(SignupParams params) async =>
      throw UnimplementedError();
}

void main() {
  group('SignInUsecase', () {
    test('forwards params to the repository and returns its success result', () async {
      const entity = SigninEntity(accessToken: 'token');
      final repository = _FakeAuthRepository(signInResult: const Right(entity));
      final usecase = SignInUsecase(repository: repository);

      const params = SignInParams(uid: 'uid', password: 'pass');
      final result = await usecase(params);

      expect(result, const Right<Failure, SigninEntity>(entity));
      expect(repository.lastSignInParams, params);
    });

    test('propagates a Failure from the repository unchanged', () async {
      const failure = AuthFailure('invalid credentials');
      final repository = _FakeAuthRepository(signInResult: const Left(failure));
      final usecase = SignInUsecase(repository: repository);

      final result = await usecase(const SignInParams(uid: 'uid', password: 'pass'));

      expect(result, const Left<Failure, SigninEntity>(failure));
    });
  });
}
