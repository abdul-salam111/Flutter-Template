import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/signin/signin_exports.dart';
// GENERATED_IMPORTS_START
// GENERATED_IMPORTS_END

part 'app_router.g.dart';

// Typed routes (go_router_builder): each route is a `GoRouteData` class
// annotated with `@TypedGoRoute<...>(path: ...)`. The class name IS the
// route's identity — there's no separate route_names.dart/route_paths.dart
// pair to keep in sync by hand; `build_runner` generates `$appRoutes`
// (used below) plus a `.location`/`.go(context)`/`.push(context)` on every
// route object from these declarations. Run
// `dart run build_runner build --delete-conflicting-outputs` after adding
// a route here (create_feature does this for you at generation time).
@TypedGoRoute<SigninRoute>(path: '/signin')
class SigninRoute extends GoRouteData with $SigninRoute {
  const SigninRoute();


  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SigninPage();
}

// GENERATED_ROUTES_START
// GENERATED_ROUTES_END

class AppNavigator {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  // Safe, context-free navigation methods — take a typed route object
  // (e.g. `const SigninRoute()`) instead of a route name/path string, so
  // there's nothing to typo and no separate route-name constant to import.
  static void go(GoRouteData route) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      route.go(context);
    }
  }

  static Future<T?> push<T extends Object?>(GoRouteData route) async {
    final context = navigatorKey.currentContext;
    if (context == null) return null;
    return route.push<T>(context);
  }

  static void replace(GoRouteData route) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      route.replace(context);
    }
  }

  static void pop() {
    final context = navigatorKey.currentContext;
    if (context != null && context.canPop()) {
      context.pop();
    }
  }
}

class AppRoutes {
  static final GoRouter router = GoRouter(
    initialLocation: const SigninRoute().location,
    navigatorKey: AppNavigator.navigatorKey,
    routes: $appRoutes,
  );
}
