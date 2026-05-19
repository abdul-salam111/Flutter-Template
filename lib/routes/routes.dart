import 'package:flutter_template/features/splash/splash_view.dart';
import 'package:get/get.dart';
import 'route_names.dart';
import '../features/auth/presentation/signin/views/signin_view.dart';
import '../features/auth/presentation/signin/dependencies/signin_binding.dart';


class AppRoutes {
  static final List<GetPage> routes = [
    GetPage(
      name: RouteNames.splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: RouteNames.signin,
      page: () => const SigninView(),
      binding: SigninBinding(),
    ),
  
  ];

  static const String initialRoute = RouteNames.splash;
}
