import '../../features/auth/data/datasources/auth_remote_datasource/auth_remote_datasource.dart';
import '../../features/auth/data/repositories_impl/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/signin_usecase.dart';
import '../../features/auth/presentation/signin/blocs/signin_bloc.dart';
import 'app_dependencies.dart';
import '../../features/auth/auth_exports.dart';

Future<void> registerAuth() async {
  // DataSource
  sl.registerLazySingleton<IAuthRemoteDatasource>(
    () => AuthRemoteDatasourceImpl(dioHelper: sl()),
  );

  // Repository
  sl.registerLazySingleton<IAuthRepository>(
    () => AuthRepositoryImpl(dataSource: sl()),
  );

  // UseCase
  sl.registerLazySingleton<SignInUsecase>(
    () => SignInUsecase(repository: sl()),
  );

  // BLoC — factory so each screen gets a fresh instance
  sl.registerFactory<SignInBloc>(() => SignInBloc(signinUsecase: sl()));
}
