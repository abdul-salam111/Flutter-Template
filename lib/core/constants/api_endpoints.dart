/// API endpoint paths for this project.
///
/// [baseUrl] is a placeholder — point it at your project's environment
/// config (see TEMPLATE_REVIEW.md §2.4) rather than hardcoding a real
/// domain here.
class ApiEndPoints {
  static const baseUrl = "https://api.example.com/v1/";
  static const String loginByUid = "${baseUrl}auth/login";
  static const String signupUser = "${baseUrl}auth/signup";
}
