import 'package:dio/dio.dart';
import '../app_exports.dart';

final sl = GetIt.instance;

Future<void> setupLocator() async {
  await coreDependencies();
  await authDependencies();
}

Future<void> coreDependencies() async {
  sl.registerLazySingleton<Dio>(() => getDio());
  sl.registerLazySingleton(() => DioHelper(dio: sl()));
  sl.registerLazySingleton(() => const LocalStorage());
  sl.registerLazySingleton(() => SessionController(localStorage: sl()));
  sl.registerLazySingleton(() => SplashServices(sessionController: sl()));
  sl.registerFactory(() => SplashCubit(splashServices: sl()));
}

/// SignIn Feature Dependencies
Future<void> authDependencies() async {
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

  // Bloc
  sl.registerFactory<SignInBloc>(() => SignInBloc(signinUsecase: sl()));
}
