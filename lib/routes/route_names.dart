/// Single source of truth for all route identifiers.
/// Values use path format (leading /) so they work directly with
/// GetX navigation AND GetPage.name — no duplication needed.
class RouteNames {
  static const String splash = '/';
  static const String signin = '/signin';
  static const String signup = '/signup';
}
