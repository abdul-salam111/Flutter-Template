import 'dart:async';
import 'package:flutter/foundation.dart';

import 'session_manager.dart';
import '../routes/routes_exports.dart';

class SplashServices {
  void isLoggedIn() {
    Future.delayed(Duration(seconds: 2), () {
      checkLoginStatus();
    });
  }

  Future<void> checkLoginStatus() async {
    try {
      await SessionController.instance.loadUserFromStorage();

      if (SessionController.instance.islogin == true) {
        AppNavigator.go(const SigninRoute());
      } else {
        AppNavigator.go(const SigninRoute());
      }
    } catch (e) {
      debugPrint('Error in checkLoginStatus: $e');
    }
  }
}
