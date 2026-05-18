class AppConstants {
  // ─── Auth ──────────────────────────────────────────────
  static const String signInBtn = 'SignIn';
  static const String youHaveLoggedInSuccessfully =
      'You have logged in successfully!';
  static const String signIn = 'Sign In';
  static const String enterYourEmail = 'Enter your email';
  static const String enterYourPassword = 'Enter your password';
  static const String email = 'Email';
  static const String password = 'Password';

  // ─── Storage Keys ─────────────────────────────────────
  static const String keyLoggedIn     = 'loggedIn';
  static const String keyToken        = 'token';
  static const String keyRefreshToken = 'refreshToken';
  static const String keyUserId       = 'userId';
  static const String keyUserDetails  = 'userDetails';
  static const String keyIsDarkMode   = 'isDarkMode';

  // ─── Network Exceptions ────────────────────────────────
  static const String unexpectedError = 'An unexpected error occurred';
  static const String noInternetConnection = 'No internet connection';
  static const String unauthorizedRequest = 'Unauthorized request';
  static const String requestTimedOut = 'Request timed out';
  static const String errorFetchingData = 'Error fetching data';
  static const String invalidRequest = 'Invalid request';
  static const String resourceNotFound = 'Resource not found';
  static const String internalServerError = 'Internal server error';
  static const String serviceUnavailable = 'Service unavailable';
  static const String invalidInput = 'Invalid input';
  static const String accessForbidden = 'Access forbidden';
  static const String tooManyRequests = 'Too many requests';
  static const String methodNotAllowed = 'Method not allowed';
}
