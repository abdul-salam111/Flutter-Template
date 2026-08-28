import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/providers/core_providers.dart';
import 'package:flutter_template/core/services/connectivity_service.dart';
import 'package:flutter_template/core/widgets/connectivity_banner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class _FakeConnectivityService implements ConnectivityService {
  final _controller = StreamController<InternetStatus>.broadcast();
  bool connected = true;

  @override
  Future<bool> get isConnected async => connected;

  @override
  Stream<InternetStatus> get onStatusChange => _controller.stream;

  void emit(InternetStatus status) => _controller.add(status);

  void dispose() => _controller.close();
}

void main() {
  testWidgets('hides the banner when online and shows it when offline', (tester) async {
    final fakeService = _FakeConnectivityService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [connectivityServiceProvider.overrideWithValue(fakeService)],
        child: const MaterialApp(
          home: ConnectivityBanner(child: Scaffold(body: Text('content'))),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('No internet connection'), findsNothing);

    fakeService.emit(InternetStatus.disconnected);
    await tester.pumpAndSettle();

    expect(find.text('No internet connection'), findsOneWidget);

    fakeService.emit(InternetStatus.connected);
    await tester.pumpAndSettle();

    expect(find.text('No internet connection'), findsNothing);

    fakeService.dispose();
  });
}
