// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signin_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Riverpod equivalent of the Bloc-sibling `SignInBloc` — form state plus
/// submission, autoDisposed with the screen (fresh instance each visit,
/// matching the old `sl.registerFactory<SignInBloc>()` semantics).

@ProviderFor(SigninController)
const signinControllerProvider = SigninControllerProvider._();

/// Riverpod equivalent of the Bloc-sibling `SignInBloc` — form state plus
/// submission, autoDisposed with the screen (fresh instance each visit,
/// matching the old `sl.registerFactory<SignInBloc>()` semantics).
final class SigninControllerProvider
    extends $NotifierProvider<SigninController, SignInFormState> {
  /// Riverpod equivalent of the Bloc-sibling `SignInBloc` — form state plus
  /// submission, autoDisposed with the screen (fresh instance each visit,
  /// matching the old `sl.registerFactory<SignInBloc>()` semantics).
  const SigninControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signinControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signinControllerHash();

  @$internal
  @override
  SigninController create() => SigninController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignInFormState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignInFormState>(value),
    );
  }
}

String _$signinControllerHash() => r'1c2cd4097d5d166be86c95a80c35bb9b53c7808c';

/// Riverpod equivalent of the Bloc-sibling `SignInBloc` — form state plus
/// submission, autoDisposed with the screen (fresh instance each visit,
/// matching the old `sl.registerFactory<SignInBloc>()` semantics).

abstract class _$SigninController extends $Notifier<SignInFormState> {
  SignInFormState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<SignInFormState, SignInFormState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SignInFormState, SignInFormState>,
              SignInFormState,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
