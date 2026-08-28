// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Persisted dark-mode flag — the Riverpod equivalent of this template's
/// Bloc-sibling `ThemeBloc`. `build()` loads the saved value on first
/// watch (no separate `LoadTheme` event needed); `MyApp` reads
/// `.valueOrNull ?? false` while it resolves.

@ProviderFor(ThemeModeNotifier)
const themeModeProvider = ThemeModeNotifierProvider._();

/// Persisted dark-mode flag — the Riverpod equivalent of this template's
/// Bloc-sibling `ThemeBloc`. `build()` loads the saved value on first
/// watch (no separate `LoadTheme` event needed); `MyApp` reads
/// `.valueOrNull ?? false` while it resolves.
final class ThemeModeNotifierProvider
    extends $AsyncNotifierProvider<ThemeModeNotifier, bool> {
  /// Persisted dark-mode flag — the Riverpod equivalent of this template's
  /// Bloc-sibling `ThemeBloc`. `build()` loads the saved value on first
  /// watch (no separate `LoadTheme` event needed); `MyApp` reads
  /// `.valueOrNull ?? false` while it resolves.
  const ThemeModeNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeModeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeModeNotifierHash();

  @$internal
  @override
  ThemeModeNotifier create() => ThemeModeNotifier();
}

String _$themeModeNotifierHash() => r'aaaa8cd294fb3a8932cec05c10fa598ccbc81c88';

/// Persisted dark-mode flag — the Riverpod equivalent of this template's
/// Bloc-sibling `ThemeBloc`. `build()` loads the saved value on first
/// watch (no separate `LoadTheme` event needed); `MyApp` reads
/// `.valueOrNull ?? false` while it resolves.

abstract class _$ThemeModeNotifier extends $AsyncNotifier<bool> {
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
