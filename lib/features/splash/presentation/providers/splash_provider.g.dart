// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'splash_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Riverpod equivalent of the Bloc-sibling `SplashCubit` — resolves to
/// `true` once the persisted session has been checked and the user is
/// logged in. `build()` runs the check automatically on first watch, no
/// separate `checkAuthStatus()` call needed.

@ProviderFor(SplashController)
const splashControllerProvider = SplashControllerProvider._();

/// Riverpod equivalent of the Bloc-sibling `SplashCubit` — resolves to
/// `true` once the persisted session has been checked and the user is
/// logged in. `build()` runs the check automatically on first watch, no
/// separate `checkAuthStatus()` call needed.
final class SplashControllerProvider
    extends $AsyncNotifierProvider<SplashController, bool> {
  /// Riverpod equivalent of the Bloc-sibling `SplashCubit` — resolves to
  /// `true` once the persisted session has been checked and the user is
  /// logged in. `build()` runs the check automatically on first watch, no
  /// separate `checkAuthStatus()` call needed.
  const SplashControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'splashControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$splashControllerHash();

  @$internal
  @override
  SplashController create() => SplashController();
}

String _$splashControllerHash() => r'f537ad14e98d1be49517e4cd6e4f0b124e00bc0c';

/// Riverpod equivalent of the Bloc-sibling `SplashCubit` — resolves to
/// `true` once the persisted session has been checked and the user is
/// logged in. `build()` runs the check automatically on first watch, no
/// separate `checkAuthStatus()` call needed.

abstract class _$SplashController extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
