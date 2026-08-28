// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signup_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Riverpod equivalent of the Bloc-sibling `SignupBloc`.

@ProviderFor(SignupController)
const signupControllerProvider = SignupControllerProvider._();

/// Riverpod equivalent of the Bloc-sibling `SignupBloc`.
final class SignupControllerProvider
    extends $NotifierProvider<SignupController, SignupFormState> {
  /// Riverpod equivalent of the Bloc-sibling `SignupBloc`.
  const SignupControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signupControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signupControllerHash();

  @$internal
  @override
  SignupController create() => SignupController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignupFormState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignupFormState>(value),
    );
  }
}

String _$signupControllerHash() => r'7e922704a1dbcb8bc2166bb8971dcd488a648d73';

/// Riverpod equivalent of the Bloc-sibling `SignupBloc`.

abstract class _$SignupController extends $Notifier<SignupFormState> {
  SignupFormState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<SignupFormState, SignupFormState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SignupFormState, SignupFormState>,
              SignupFormState,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
