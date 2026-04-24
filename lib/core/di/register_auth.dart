import '../../features/auth/data/datasources/auth_remote_datasource/auth_remote_datasource.dart';
import '../../features/auth/data/repositories_impl/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/signin_usecase.dart';
import '../../features/auth/presentation/signin/blocs/signin_bloc.dart';
import 'app_dependencies.dart';
import '../../features/auth/presentation/signup/blocs/signup_bloc.dart';

Future<void> registerAuth() async {
  // DataSource
  sl.registerLazySingleton<IAuthRemoteDatasource>(
    () => AuthRemoteDatasourceImpl(dioHelper: sl()),
  );

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(dataSource: sl()),
  );

  // UseCase
  sl.registerLazySingleton<SignInUsecase>(
    () => SignInUsecase(repository: sl()),
  );

  // BLoC
  sl.registerFactory<SignInBloc>(() => SignInBloc(signinUsecase: sl()));
  // BLoC — Signup screen
  sl.registerFactory<SignupBloc>(
    () => SignupBloc(/* inject usecases: someUsecase: sl() */),
  );
}
