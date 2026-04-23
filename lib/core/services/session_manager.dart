import 'dart:convert';

import '../../app_exports.dart';

class SessionController {
  final LocalStorage _localStorage;

  SessionController({required LocalStorage localStorage})
      : _localStorage = localStorage;

  UserToken getUserDetails = const UserToken();
  bool isLoggedIn = false;
  String? userId;

  Future<void> saveUserInStorage(UserToken user) async {
    await _localStorage.setValues(StorageKeys.userDetails, jsonEncode(user));
    await _localStorage.setValues(StorageKeys.loggedIn, 'true');
    await _localStorage.setValues(StorageKeys.token, user.accessToken ?? '');
  }

  Future<void> getUserFromStorage() async {
    try {
      final userData = await _localStorage.readValues(StorageKeys.userDetails);
      if (userData != null) {
        getUserDetails = UserToken.fromJson(jsonDecode(userData));
      }
      final loggedIn = await _localStorage.readValues(StorageKeys.loggedIn);
      isLoggedIn = loggedIn == 'true';
    } catch (_) {
      rethrow;
    }
  }

  Future<void> clearSession() async {
    await _localStorage.clearValues(StorageKeys.userDetails);
    await _localStorage.clearValues(StorageKeys.loggedIn);
    await _localStorage.clearValues(StorageKeys.token);
    getUserDetails = const UserToken();
    isLoggedIn = false;
    userId = null;
  }
}
