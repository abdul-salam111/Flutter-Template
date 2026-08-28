import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/shared/domain/failures/failure.dart';
import 'package:flutter_template/features/auth/auth_providers.dart';
import 'package:flutter_template/features/auth/domain/entities/auth_entity.dart';
import 'package:flutter_template/features/auth/domain/entities/signin_params.dart';
import 'package:flutter_template/features/auth/domain/entities/signup_params.dart';
import 'package:flutter_template/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_template/features/auth/domain/usecases/signin_usecase.dart';
import 'package:flutter_template/features/auth/presentation/signin/providers/signin_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeAuthRepository implements IAuthRepository {
  _FakeAuthRepository(this.result);

  final Either<Failure, SigninEntity> result;

  @override
  Future<Either<Failure, SigninEntity>> signInById(SignInParams params) async => result;

  @override
  Future<Either<Failure, SigninEntity>> signup(SignupParams params) async =>
      throw UnimplementedError();
}

void main() {
  group('SigninController', () {
    test('emailChanged/passwordChanged update form fields without touching submission', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(signinControllerProvider.notifier);
      notifier.emailChanged('a@b.com');
      notifier.passwordChanged('secret');

      final state = container.read(signinControllerProvider);
      expect(state.email, 'a@b.com');
      expect(state.password, 'secret');
      expect(state.submission, isNull);
    });

    test('submit() transitions submission through loading -> data on success', () async {
      const entity = SigninEntity(accessToken: 'token');
      final repository = _FakeAuthRepository(const Right(entity));
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          signInUsecaseProvider.overrideWithValue(SignInUsecase(repository: repository)),
        ],
      );
      addTearDown(container.dispose);

      final submissions = <AsyncValue<SigninEntity>?>[];
      container.listen(
        signinControllerProvider,
        (previous, next) => submissions.add(next.submission),
      );

      await container.read(signinControllerProvider.notifier).submit();

      expect(submissions.length, 2);
      expect(submissions[0], isA<AsyncLoading<SigninEntity>>());
      expect(submissions[1]!.value, entity);
    });

    test('submit() surfaces a Failure as AsyncError', () async {
      const failure = AuthFailure('invalid credentials');
      final repository = _FakeAuthRepository(const Left(failure));
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          signInUsecaseProvider.overrideWithValue(SignInUsecase(repository: repository)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(signinControllerProvider.notifier).submit();

      final submission = container.read(signinControllerProvider).submission;
      expect(submission, isA<AsyncError<SigninEntity>>());
      expect(submission!.error, isA<AuthFailure>());
    });
  });
}
