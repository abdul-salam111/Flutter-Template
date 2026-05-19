// lib/core/theme/theme_controller.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_template/core/local_storage/storage.dart';

class ThemeController extends GetxController {
  static ThemeController get to => Get.find();

  final _storage = LocalStorage();
  final String _key = StorageKeys.isDarkMode;

  final RxBool _isDarkMode = false.obs;
  bool get isDarkMode => _isDarkMode.value;

  ThemeMode get themeMode => isDarkMode ? ThemeMode.dark : ThemeMode.light;

  @override
  void onInit() {
    super.onInit();
    // loadTheme() is awaited in AppBindings.dependencies() before runApp.
    // Do not call it here — that would race against the blocking startup load.
  }

  /// Public awaitable version — call this from AppBindings to block until
  /// the persisted theme is restored before the first frame is drawn.
  Future<void> loadTheme() async {
    final value = await _storage.readValues(_key);
    _isDarkMode.value = (value == 'true');
    _updateSystemUIOverlay();
  }

  // Toggle theme
  Future<void> toggleTheme() async {
    _isDarkMode.value = !_isDarkMode.value;
    await _storage.setValues(_key, _isDarkMode.value.toString());
    _updateSystemUIOverlay();
  }

  // Set a specific theme
  Future<void> setTheme(bool isDark) async {
    _isDarkMode.value = isDark;
    await _storage.setValues(_key, isDark.toString());
    _updateSystemUIOverlay();
  }

  // Update system UI overlay style
  void _updateSystemUIOverlay() {
    SystemChrome.setSystemUIOverlayStyle(
      isDarkMode ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    );
  }
}
