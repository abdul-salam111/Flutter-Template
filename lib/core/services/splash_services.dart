import 'package:get/get.dart';

import '../../routes/routes_exports.dart';
import 'services_exports.dart';

class SplashServices {
  void isLoggedIn() {
    Future.delayed(const Duration(seconds: 2), checkLoginStatus);
  }

  Future<void> checkLoginStatus() async {
    try {
      await SessionController.instance.loadSession();

      if (SessionController.instance.isLoggedIn) {
        // TODO: Replace with your authenticated home route e.g. RouteNames.home
        Get.offAllNamed(RouteNames.signin);
      } else {
        Get.offAllNamed(RouteNames.signin);
      }
    } catch (e) {
      Get.offAllNamed(RouteNames.signin);
    }
  }
}
