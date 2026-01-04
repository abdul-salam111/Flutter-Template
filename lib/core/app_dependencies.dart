import 'package:dio/dio.dart';
import '../app_exports.dart';

final sl = GetIt.instance;

Future<void> setupLocator() async {
  await coreDependencies();

  await signinDependencies();
}

Future<void> coreDependencies() async {
  sl.registerLazySingleton<Dio>(() => Dio());
  sl.registerLazySingleton(() => DioHelper(dio: sl()));
}

/// SignIn Feature Dependencies
Future<void> signinDependencies() async {
  // DataSource
  sl.registerLazySingleton<IRemoteSigninDataSource>(
    () => RemoteSigninDataSourceImpl(dioHelper: sl()),
  );

  // Repository
  sl.registerLazySingleton<ISigninRepository>(
    () => SigninRepositoryImpl(dataSource: sl()),
  );

  // UseCase
  sl.registerLazySingleton<SignInUsecase>(
    () => SignInUsecase(repository: sl()),
  );

  // Bloc
  sl.registerFactory<SignInBloc>(
    () => SignInBloc(signinUsecase: sl()),
  );
}
