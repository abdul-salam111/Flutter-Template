import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../local_storage/storage.dart';
import '../services/connectivity_service.dart';
import '../services/session_manager.dart';
import '../services/splash_services.dart';

part 'core_providers.g.dart';

/// App-wide singletons — the Riverpod equivalent of this template's old
/// `register_core.dart` (`sl.registerLazySingleton`). `keepAlive: true`
/// mirrors GetIt's lazy-singleton semantics: created once, reused for the
/// app's lifetime.
@Riverpod(keepAlive: true)
LocalStorage localStorage(Ref ref) => LocalStorage();

@Riverpod(keepAlive: true)
SessionController sessionController(Ref ref) =>
    SessionController(localStorage: ref.watch(localStorageProvider));

@Riverpod(keepAlive: true)
SplashServices splashServices(Ref ref) =>
    SplashServices(sessionController: ref.watch(sessionControllerProvider));

@Riverpod(keepAlive: true)
ConnectivityService connectivityService(Ref ref) => ConnectivityService();
