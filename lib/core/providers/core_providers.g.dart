// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'core_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// App-wide singletons — the Riverpod equivalent of this template's old
/// `register_core.dart` (`sl.registerLazySingleton`). `keepAlive: true`
/// mirrors GetIt's lazy-singleton semantics: created once, reused for the
/// app's lifetime.

@ProviderFor(localStorage)
const localStorageProvider = LocalStorageProvider._();

/// App-wide singletons — the Riverpod equivalent of this template's old
/// `register_core.dart` (`sl.registerLazySingleton`). `keepAlive: true`
/// mirrors GetIt's lazy-singleton semantics: created once, reused for the
/// app's lifetime.

final class LocalStorageProvider
    extends $FunctionalProvider<LocalStorage, LocalStorage, LocalStorage>
    with $Provider<LocalStorage> {
  /// App-wide singletons — the Riverpod equivalent of this template's old
  /// `register_core.dart` (`sl.registerLazySingleton`). `keepAlive: true`
  /// mirrors GetIt's lazy-singleton semantics: created once, reused for the
  /// app's lifetime.
  const LocalStorageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localStorageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localStorageHash();

  @$internal
  @override
  $ProviderElement<LocalStorage> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LocalStorage create(Ref ref) {
    return localStorage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocalStorage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocalStorage>(value),
    );
  }
}

String _$localStorageHash() => r'aecd3756911402c30dffd6f30d9d72bf31d02da1';

@ProviderFor(sessionController)
const sessionControllerProvider = SessionControllerProvider._();

final class SessionControllerProvider
    extends
        $FunctionalProvider<
          SessionController,
          SessionController,
          SessionController
        >
    with $Provider<SessionController> {
  const SessionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionControllerHash();

  @$internal
  @override
  $ProviderElement<SessionController> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SessionController create(Ref ref) {
    return sessionController(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SessionController value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SessionController>(value),
    );
  }
}

String _$sessionControllerHash() => r'a3fcb50b77bfe3a104fb14a5843d7f3925265cba';

@ProviderFor(splashServices)
const splashServicesProvider = SplashServicesProvider._();

final class SplashServicesProvider
    extends $FunctionalProvider<SplashServices, SplashServices, SplashServices>
    with $Provider<SplashServices> {
  const SplashServicesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'splashServicesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$splashServicesHash();

  @$internal
  @override
  $ProviderElement<SplashServices> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SplashServices create(Ref ref) {
    return splashServices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SplashServices value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SplashServices>(value),
    );
  }
}

String _$splashServicesHash() => r'10f5358e53f6856a58c4c9371a4d2e6437fc6e8b';

@ProviderFor(connectivityService)
const connectivityServiceProvider = ConnectivityServiceProvider._();

final class ConnectivityServiceProvider
    extends
        $FunctionalProvider<
          ConnectivityService,
          ConnectivityService,
          ConnectivityService
        >
    with $Provider<ConnectivityService> {
  const ConnectivityServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectivityServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectivityServiceHash();

  @$internal
  @override
  $ProviderElement<ConnectivityService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ConnectivityService create(Ref ref) {
    return connectivityService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectivityService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectivityService>(value),
    );
  }
}

String _$connectivityServiceHash() =>
    r'a41855a7e07cfa28457d4a8747cbc16077f207b4';
