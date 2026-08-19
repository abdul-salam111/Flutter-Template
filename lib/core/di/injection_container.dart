import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../networks/networks_exports.dart';
import '../theme/theme_exports.dart';
import '../../features/signin/signin_exports.dart';
// GENERATED_IMPORTS_START
// GENERATED_IMPORTS_END

final sl = GetIt.instance;

Future<void> setupLocator() async {
  await coreDependencies();

  await authDependencies();
  // GENERATED_SETUP_CALLS_START
  // GENERATED_SETUP_CALLS_END
}

Future<void> coreDependencies() async {
  sl.registerLazySingleton<Dio>(() => getDio());
  sl.registerLazySingleton(() => DioHelper(sl()));
  sl.registerLazySingleton(() => ThemeController());
}

/// SignIn Feature Dependencies
Future<void> authDependencies() async {
  // DataSource
  sl.registerLazySingleton<IRemoteSigninDataSource>(
    () => RemoteSigninDataSourceImpl(dioHelper: sl()),
  );

  // Repository
  sl.registerLazySingleton<ISigninRepository>(
    () => SigninRepositoryImpl(dataSource: sl()),
  );

  // UseCase
  sl.registerLazySingleton<SigninUsecase>(
    () => SigninUsecase(repository: sl()),
  );

  // provider
  sl.registerFactory<SigninViewModel>(
    () => SigninViewModel(signinUsecase: sl()),
  );
}

// GENERATED_DEPENDENCIES_START
// GENERATED_DEPENDENCIES_END
