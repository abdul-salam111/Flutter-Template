import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../core/providers/core_providers.dart';
import '../features/auth/auth_exports.dart';
import '../features/splash/splash_exports.dart';
import 'route_names.dart';
import 'route_paths.dart';

part 'routes.g.dart';

/// Routes that do not require the user to be authenticated.
const _publicRoutes = {RoutePaths.splash, RoutePaths.signin, RoutePaths.signup};

/// `GoRouter` itself as a provider — `keepAlive: true` so it's built once
/// and reused for the app's lifetime (go_router state shouldn't be torn
/// down and rebuilt on every rebuild the way an autoDispose provider would).
/// `redirect` reads `sessionControllerProvider` with `ref.read`, not
/// `ref.watch` — go_router already re-runs `redirect` on every navigation
/// attempt, so this only needs the current value, not reactive rebuilds.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: RoutePaths.splash,
    redirect: (context, state) {
      final isLoggedIn = ref.read(sessionControllerProvider).isLoggedIn;
      final location = state.matchedLocation;
      final isPublic = _publicRoutes.contains(location);

      // Unauthenticated user trying to access a protected route → signin
      if (!isLoggedIn && !isPublic) return RoutePaths.signin;

      // Logged-in user landing on signin → send to home
      // Uncomment once the home route exists:
      // if (isLoggedIn && location == RoutePaths.signin) return RoutePaths.home;

      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        name: RouteNames.splash,
        builder: (context, state) => const SplashView(),
      ),
      GoRoute(
        path: RoutePaths.signin,
        name: RouteNames.signin,
        builder: (context, state) => const SignInView(),
      ),
      GoRoute(
        path: RoutePaths.signup,
        name: RouteNames.signup,
        builder: (context, state) => const SignUpView(),
      ),
    ],
  );
}
