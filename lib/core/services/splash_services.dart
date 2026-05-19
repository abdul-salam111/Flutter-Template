import '../../app_exports.dart';

class SplashServices {
  void isLoggedIn() {
    Future.delayed(const Duration(seconds: 2), checkLoginStatus);
  }

  Future<void> checkLoginStatus() async {
    try {
      await SessionController.instance.loadSession();

      if (SessionController.instance.isLoggedIn) {
        // TODO: Replace with your authenticated home route
        Get.offAllNamed(RoutePaths.signin);
      } else {
        Get.offAllNamed(RoutePaths.signin);
      }
    } catch (e) {
      Get.offAllNamed(RoutePaths.signin);
    }
  }
}
