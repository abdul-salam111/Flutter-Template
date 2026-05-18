import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import '../constants/api_endpoints.dart';
import '../networks/interceptors/auth_interceptor.dart';
import '../services/session_manager.dart';
import 'register_auth.dart';
import 'register_core.dart';
import 'register_network.dart';
import 'register_splash.dart';
import 'register_profile.dart';

/// Global service locator instance.
/// Import this file wherever [sl] or [setupLocator] is needed.
final sl = GetIt.instance;

Future<void> setupLocator() async {
  await registerNetwork();
  await registerCore();

  sl<Dio>().interceptors.add(
    AuthInterceptor(
      sessionController: sl<SessionController>(),
      appToken: ApiEndPoints.appToken,
    ),
  );

  await registerSplash();
  await registerAuth();
  await profileDependencies();
}
