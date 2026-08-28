import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/providers/core_providers.dart';

part 'splash_provider.g.dart';

/// Riverpod equivalent of the Bloc-sibling `SplashCubit` — resolves to
/// `true` once the persisted session has been checked and the user is
/// logged in. `build()` runs the check automatically on first watch, no
/// separate `checkAuthStatus()` call needed.
@riverpod
class SplashController extends _$SplashController {
  @override
  Future<bool> build() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    final splashServices = ref.read(splashServicesProvider);
    return splashServices.checkLoginStatus();
  }
}
