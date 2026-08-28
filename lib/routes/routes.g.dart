// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routes.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `GoRouter` itself as a provider — `keepAlive: true` so it's built once
/// and reused for the app's lifetime (go_router state shouldn't be torn
/// down and rebuilt on every rebuild the way an autoDispose provider would).
/// `redirect` reads `sessionControllerProvider` with `ref.read`, not
/// `ref.watch` — go_router already re-runs `redirect` on every navigation
/// attempt, so this only needs the current value, not reactive rebuilds.

@ProviderFor(appRouter)
const appRouterProvider = AppRouterProvider._();

/// `GoRouter` itself as a provider — `keepAlive: true` so it's built once
/// and reused for the app's lifetime (go_router state shouldn't be torn
/// down and rebuilt on every rebuild the way an autoDispose provider would).
/// `redirect` reads `sessionControllerProvider` with `ref.read`, not
/// `ref.watch` — go_router already re-runs `redirect` on every navigation
/// attempt, so this only needs the current value, not reactive rebuilds.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// `GoRouter` itself as a provider — `keepAlive: true` so it's built once
  /// and reused for the app's lifetime (go_router state shouldn't be torn
  /// down and rebuilt on every rebuild the way an autoDispose provider would).
  /// `redirect` reads `sessionControllerProvider` with `ref.read`, not
  /// `ref.watch` — go_router already re-runs `redirect` on every navigation
  /// attempt, so this only needs the current value, not reactive rebuilds.
  const AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'54c96669edb83e33484b450c60f0bae26e2ddd06';
