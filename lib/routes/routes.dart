import 'package:go_router/go_router.dart';
import 'route_paths.dart';
import 'route_names.dart';
import '../features/signin/presentation/views/signin_view.dart';

class AppRoutes {
  static final GoRouter router = GoRouter(
    initialLocation: RoutePaths.signin,
    routes: [
      GoRoute(
        path: RoutePaths.signin,
        name: RouteNames.signin,
        builder: (context, state) => const SignInView(),
      ),
    ],
  );
}
