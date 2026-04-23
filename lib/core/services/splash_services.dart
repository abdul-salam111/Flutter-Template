import '../../app_exports.dart';

class SplashServices {
  final SessionController _sessionController;

  SplashServices({required SessionController sessionController})
      : _sessionController = sessionController;

  Future<bool> checkLoginStatus() async {
    await _sessionController.getUserFromStorage();
    return _sessionController.isLoggedIn;
  }
}
