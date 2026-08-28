// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'network_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dio)
const dioProvider = DioProvider._();

final class DioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  const DioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioHash() => r'3727ce5da30905f047c9231aec19051bcf355495';

@ProviderFor(dioHelper)
const dioHelperProvider = DioHelperProvider._();

final class DioHelperProvider
    extends $FunctionalProvider<DioHelper, DioHelper, DioHelper>
    with $Provider<DioHelper> {
  const DioHelperProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioHelperProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioHelperHash();

  @$internal
  @override
  $ProviderElement<DioHelper> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DioHelper create(Ref ref) {
    return dioHelper(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DioHelper value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DioHelper>(value),
    );
  }
}

String _$dioHelperHash() => r'1906c0818fb04bd2086d0563178584ebf039d1a5';
