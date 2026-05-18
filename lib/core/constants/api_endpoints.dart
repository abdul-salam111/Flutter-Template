class ApiEndPoints {
  static const String baseUrl = 'YOUR_API_BASE_URL';
  static const String appToken = 'YOUR_STATIC_APP_TOKEN';

  static const String loginByUid = '${baseUrl}user/signInById';
  static const String signupUser = '${baseUrl}user/signup';
  static const String accounts = '${baseUrl}accounts';
  static const String forgotPassword = '${baseUrl}TODO/auth/forgot_password'; // TODO: replace with real path
  static const String products = '${baseUrl}products';
}
