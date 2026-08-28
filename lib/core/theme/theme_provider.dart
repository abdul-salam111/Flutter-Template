import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../local_storage/storage.dart';
import '../providers/core_providers.dart';

part 'theme_provider.g.dart';

/// Persisted dark-mode flag — the Riverpod equivalent of this template's
/// Bloc-sibling `ThemeBloc`. `build()` loads the saved value on first
/// watch (no separate `LoadTheme` event needed); `MyApp` reads
/// `.value ?? false` while it resolves.
@Riverpod(keepAlive: true)
class ThemeModeNotifier extends _$ThemeModeNotifier {
  @override
  Future<bool> build() async {
    final localStorage = ref.watch(localStorageProvider);
    final value = await localStorage.readValues(StorageKeys.isDarkMode);
    final isDark = value == 'true';
    _updateSystemUIOverlay(isDark);
    return isDark;
  }

  Future<void> toggle() => setDark(!(state.value ?? false));

  Future<void> setDark(bool isDark) async {
    final localStorage = ref.read(localStorageProvider);
    await localStorage.setValues(StorageKeys.isDarkMode, isDark.toString());
    _updateSystemUIOverlay(isDark);
    state = AsyncValue.data(isDark);
  }

  void _updateSystemUIOverlay(bool isDark) {
    SystemChrome.setSystemUIOverlayStyle(
      isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    );
  }
}
