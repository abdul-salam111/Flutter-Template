import 'package:flutter_template/features/splash/splash_view.dart';
import 'package:get/get.dart';
import 'route_names.dart';
import '../features/auth/presentation/signin/views/signin_view.dart';
import '../features/auth/presentation/signin/dependencies/signin_binding.dart';
import '../features/auth/presentation/signup/views/signup_view.dart';
import '../features/auth/presentation/signup/dependencies/signup_binding.dart';

class AppRoutes {
  static final List<GetPage> routes = [
    GetPage(name: RouteNames.splash, page: () => const SplashView()),
    GetPage(
      name: RouteNames.signin,
      page: () => const SigninView(),
      binding: SigninBinding(),
    ),
    GetPage(
      name: RouteNames.signup,
      page: () => const SignupView(),
      binding: SignupBinding(),
    ),
  ];

  static const String initialRoute = RouteNames.splash;
}
