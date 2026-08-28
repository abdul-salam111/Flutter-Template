import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/networks/network_manager/app_logger.dart';
import 'core/theme/theme_exports.dart';
import 'core/widgets/connectivity_banner.dart';
import 'l10n/generated/app_localizations.dart';
import 'routes/routes_exports.dart';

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
        ErrorWidget.builder = (details) =>
            const Material(child: Center(child: Text('Something went wrong.')));
      }

      runApp(const ProviderScope(child: MyApp()));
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
    appLogger.e('Uncaught error', error: error, stackTrace: stack);
  }
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider).value ?? false;
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Flutter Project',
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) =>
          ConnectivityBanner(child: child ?? const SizedBox.shrink()),
    );
  }
}
