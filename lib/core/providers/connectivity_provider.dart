import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'core_providers.dart';

part 'connectivity_provider.g.dart';

/// App-wide connectivity state — emits `true` while the device has no
/// internet access. Watched once at the app root (see `ConnectivityBanner`)
/// so any screen can react to it without wiring its own listener — the
/// Riverpod equivalent of this template's Bloc-sibling `ConnectivityCubit`.
@Riverpod(keepAlive: true)
Stream<bool> isOffline(Ref ref) async* {
  final connectivityService = ref.watch(connectivityServiceProvider);
  yield !(await connectivityService.isConnected);
  yield* connectivityService.onStatusChange.map(
    (status) => status == InternetStatus.disconnected,
  );
}
