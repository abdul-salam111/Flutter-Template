import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../core/providers/network_providers.dart';
import 'data/datasources/auth_remote_datasource/auth_remote_datasource.dart';
import 'data/repositories_impl/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/signin_usecase.dart';
import 'domain/usecases/signup_usecase.dart';

part 'auth_providers.g.dart';

/// DataSource → Repository → Usecase, the Riverpod equivalent of this
/// template's Bloc-sibling `register_auth.dart` (`sl.registerLazySingleton`).
@Riverpod(keepAlive: true)
IAuthRemoteDatasource authRemoteDatasource(Ref ref) =>
    AuthRemoteDatasourceImpl(dioHelper: ref.watch(dioHelperProvider));

@Riverpod(keepAlive: true)
IAuthRepository authRepository(Ref ref) =>
    AuthRepositoryImpl(dataSource: ref.watch(authRemoteDatasourceProvider));

@Riverpod(keepAlive: true)
SignInUsecase signInUsecase(Ref ref) =>
    SignInUsecase(repository: ref.watch(authRepositoryProvider));

@Riverpod(keepAlive: true)
SignupUsecase signupUsecase(Ref ref) =>
    SignupUsecase(repository: ref.watch(authRepositoryProvider));
