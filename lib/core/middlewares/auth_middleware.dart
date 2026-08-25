import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../services/session_manager.dart';
import '../../routes/route_names.dart';

/// Protects a route from unauthenticated access.
///
/// Attach to any [GetPage] that requires a signed-in user:
/// ```dart
/// GetPage(
///   name: RouteNames.home,
///   page: () => const HomeView(),
///   binding: HomeBinding(),
///   middlewares: [AuthMiddleware()],
/// ),
/// ```
/// If [SessionController.instance.isLoggedIn] is false, navigation is
/// redirected to [RouteNames.signin] before the page ever builds.
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    if (!SessionController.instance.isLoggedIn) {
      return const RouteSettings(name: RouteNames.signin);
    }
    return null;
  }
}

/// Redirects an already-authenticated user away from a guest-only route
/// (sign in / sign up) to [redirectTo] — e.g. your authenticated home route.
///
/// Not attached to any [GetPage] by default: this template has no
/// authenticated landing route yet (see the TODO in
/// `SplashServices.checkLoginStatus()`). Once you add one, wire it up
/// with:
/// ```dart
/// GetPage(
///   name: RouteNames.signin,
///   page: () => const SigninView(),
///   binding: SigninBinding(),
///   middlewares: [GuestMiddleware(redirectTo: RouteNames.home)],
/// ),
/// ```
class GuestMiddleware extends GetMiddleware {
  final String redirectTo;
  GuestMiddleware({required this.redirectTo});

  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    if (SessionController.instance.isLoggedIn) {
      return RouteSettings(name: redirectTo);
    }
    return null;
  }
}
