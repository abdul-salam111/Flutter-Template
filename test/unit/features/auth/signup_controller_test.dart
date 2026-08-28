import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/shared/domain/failures/failure.dart';
import 'package:flutter_template/features/auth/auth_providers.dart';
import 'package:flutter_template/features/auth/domain/entities/auth_entity.dart';
import 'package:flutter_template/features/auth/domain/entities/signin_params.dart';
import 'package:flutter_template/features/auth/domain/entities/signup_params.dart';
import 'package:flutter_template/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_template/features/auth/domain/usecases/signup_usecase.dart';
import 'package:flutter_template/features/auth/presentation/signup/providers/signup_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeAuthRepository implements IAuthRepository {
  _FakeAuthRepository(this.result);

  final Either<Failure, SigninEntity> result;

  @override
  Future<Either<Failure, SigninEntity>> signInById(SignInParams params) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, SigninEntity>> signup(SignupParams params) async => result;
}

void main() {
  group('SignupController', () {
    test('field-change methods update state independently', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(signupControllerProvider.notifier);
      notifier.nameChanged('name');
      notifier.emailChanged('a@b.com');
      notifier.passwordChanged('secret');
      notifier.confirmPasswordChanged('secret');

      final state = container.read(signupControllerProvider);
      expect(state.name, 'name');
      expect(state.email, 'a@b.com');
      expect(state.password, 'secret');
      expect(state.confirmPassword, 'secret');
      expect(state.submission, isNull);
    });

    test('submit() transitions submission through loading -> data on success', () async {
      const entity = SigninEntity(accessToken: 'token');
      final repository = _FakeAuthRepository(const Right(entity));
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          signupUsecaseProvider.overrideWithValue(SignupUsecase(repository: repository)),
        ],
      );
      addTearDown(container.dispose);

      final submissions = <AsyncValue<SigninEntity>?>[];
      container.listen(
        signupControllerProvider,
        (previous, next) => submissions.add(next.submission),
      );

      await container.read(signupControllerProvider.notifier).submit();

      expect(submissions.length, 2);
      expect(submissions[0], isA<AsyncLoading<SigninEntity>>());
      expect(submissions[1]!.value, entity);
    });

    test('submit() surfaces a Failure as AsyncError', () async {
      const failure = ServerFailure('boom');
      final repository = _FakeAuthRepository(const Left(failure));
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          signupUsecaseProvider.overrideWithValue(SignupUsecase(repository: repository)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(signupControllerProvider.notifier).submit();

      final submission = container.read(signupControllerProvider).submission;
      expect(submission, isA<AsyncError<SigninEntity>>());
      expect(submission!.error, isA<ServerFailure>());
    });
  });
}
