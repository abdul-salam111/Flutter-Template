// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [$signinRoute];

RouteBase get $signinRoute => GoRouteData.$route(
  path: '/signin',
  hasOverriddenOnExit: false,
  factory: $SigninRoute._fromState,
);

mixin $SigninRoute on GoRouteData {
  static SigninRoute _fromState(GoRouterState state) => const SigninRoute();

  @override
  String get location => GoRouteData.$location('/signin');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
