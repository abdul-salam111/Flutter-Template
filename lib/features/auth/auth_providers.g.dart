// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// DataSource → Repository → Usecase, the Riverpod equivalent of this
/// template's Bloc-sibling `register_auth.dart` (`sl.registerLazySingleton`).

@ProviderFor(authRemoteDatasource)
const authRemoteDatasourceProvider = AuthRemoteDatasourceProvider._();

/// DataSource → Repository → Usecase, the Riverpod equivalent of this
/// template's Bloc-sibling `register_auth.dart` (`sl.registerLazySingleton`).

final class AuthRemoteDatasourceProvider
    extends
        $FunctionalProvider<
          IAuthRemoteDatasource,
          IAuthRemoteDatasource,
          IAuthRemoteDatasource
        >
    with $Provider<IAuthRemoteDatasource> {
  /// DataSource → Repository → Usecase, the Riverpod equivalent of this
  /// template's Bloc-sibling `register_auth.dart` (`sl.registerLazySingleton`).
  const AuthRemoteDatasourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRemoteDatasourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRemoteDatasourceHash();

  @$internal
  @override
  $ProviderElement<IAuthRemoteDatasource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  IAuthRemoteDatasource create(Ref ref) {
    return authRemoteDatasource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IAuthRemoteDatasource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IAuthRemoteDatasource>(value),
    );
  }
}

String _$authRemoteDatasourceHash() =>
    r'bdce02d4de0b4c17ae4c4599bc51e4d5fe97d138';

@ProviderFor(authRepository)
const authRepositoryProvider = AuthRepositoryProvider._();

final class AuthRepositoryProvider
    extends
        $FunctionalProvider<IAuthRepository, IAuthRepository, IAuthRepository>
    with $Provider<IAuthRepository> {
  const AuthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRepositoryHash();

  @$internal
  @override
  $ProviderElement<IAuthRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IAuthRepository create(Ref ref) {
    return authRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IAuthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IAuthRepository>(value),
    );
  }
}

String _$authRepositoryHash() => r'66db5bdcc7868429c21618f0b5021b2fa829b479';

@ProviderFor(signInUsecase)
const signInUsecaseProvider = SignInUsecaseProvider._();

final class SignInUsecaseProvider
    extends $FunctionalProvider<SignInUsecase, SignInUsecase, SignInUsecase>
    with $Provider<SignInUsecase> {
  const SignInUsecaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signInUsecaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signInUsecaseHash();

  @$internal
  @override
  $ProviderElement<SignInUsecase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SignInUsecase create(Ref ref) {
    return signInUsecase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignInUsecase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignInUsecase>(value),
    );
  }
}

String _$signInUsecaseHash() => r'4109f28aea9b0c2e868b2f71d53772ed2572ada1';

@ProviderFor(signupUsecase)
const signupUsecaseProvider = SignupUsecaseProvider._();

final class SignupUsecaseProvider
    extends $FunctionalProvider<SignupUsecase, SignupUsecase, SignupUsecase>
    with $Provider<SignupUsecase> {
  const SignupUsecaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signupUsecaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signupUsecaseHash();

  @$internal
  @override
  $ProviderElement<SignupUsecase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SignupUsecase create(Ref ref) {
    return signupUsecase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignupUsecase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignupUsecase>(value),
    );
  }
}

String _$signupUsecaseHash() => r'5ed3af939e27024161fb9dd28738495a433ba431';
