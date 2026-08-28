// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connectivity_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// App-wide connectivity state — emits `true` while the device has no
/// internet access. Watched once at the app root (see `ConnectivityBanner`)
/// so any screen can react to it without wiring its own listener — the
/// Riverpod equivalent of this template's Bloc-sibling `ConnectivityCubit`.

@ProviderFor(isOffline)
const isOfflineProvider = IsOfflineProvider._();

/// App-wide connectivity state — emits `true` while the device has no
/// internet access. Watched once at the app root (see `ConnectivityBanner`)
/// so any screen can react to it without wiring its own listener — the
/// Riverpod equivalent of this template's Bloc-sibling `ConnectivityCubit`.

final class IsOfflineProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// App-wide connectivity state — emits `true` while the device has no
  /// internet access. Watched once at the app root (see `ConnectivityBanner`)
  /// so any screen can react to it without wiring its own listener — the
  /// Riverpod equivalent of this template's Bloc-sibling `ConnectivityCubit`.
  const IsOfflineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isOfflineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isOfflineHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return isOffline(ref);
  }
}

String _$isOfflineHash() => r'0c21aee92ed8ca2e0e900669742c4b626af1f359';
