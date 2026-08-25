import 'package:flutter/foundation.dart';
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
        // TODO: Replace with your authenticated home route, e.g.
        // Get.offAllNamed(RouteNames.home). Both branches currently go to
        // signin because this template has no authenticated route yet.
        Get.offAllNamed(RouteNames.signin);
      } else {
        Get.offAllNamed(RouteNames.signin);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('SplashServices.checkLoginStatus failed: $e');
      Get.offAllNamed(RouteNames.signin);
    }
  }
}
