import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/app_dependencies.dart';
import 'core/theme/theme.dart';
import 'core/theme/theme_controller.dart';
import 'routes/routes.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Errors caught by the Flutter framework (build/layout/paint).
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        _reportError(details.exception, details.stack);
      };

      // Errors from outside the Flutter framework (platform channels, etc).
      PlatformDispatcher.instance.onError = (error, stack) {
        _reportError(error, stack);
        return true;
      };

      if (!kDebugMode) {
        // Release builds: show a generic message instead of the red
        // "Error" screen when a widget fails to build.
        ErrorWidget.builder = (details) => const Material(
              child: Center(child: Text('Something went wrong.')),
            );
      }

      await AppBindings().dependencies();
      runApp(const MyApp());
    },
    // Errors from anything outside the two handlers above — e.g. an
    // un-awaited Future that throws.
    (error, stack) => _reportError(error, stack),
  );
}

/// Single funnel for uncaught errors. Wire a crash reporting service
/// (Firebase Crashlytics, Sentry, ...) here later — right now it only
/// logs, and only in debug builds.
void _reportError(Object error, StackTrace? stack) {
  if (kDebugMode) {
    debugPrint('Uncaught error: $error');
    if (stack != null) debugPrint('$stack');
  }
  // TODO: forward to a crash reporting service once one is added.
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return Obx(
      () => GetMaterialApp(
        title: 'Flutter Project',
        theme: AppThemes.lightTheme,
        darkTheme: AppThemes.darkTheme,
        themeMode: ThemeController.to.themeMode,
        debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.initialRoute,
        getPages: AppRoutes.routes,
      ),
    );
  }
}
