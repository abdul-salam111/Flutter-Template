import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/shared/domain/failures/failure.dart';
import 'package:flutter_template/core/widgets/async_value_widget.dart';
import 'package:flutter_template/core/widgets/empty_state_widget.dart';
import 'package:flutter_template/core/widgets/error_state_widget.dart';
import 'package:flutter_template/core/widgets/loading_indicator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget pumpableTree({
    required AsyncValue<String> value,
    VoidCallback? onRetry,
    bool Function(String)? isEmpty,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: AsyncValueWidget<String>(
          value: value,
          onRetry: onRetry,
          isEmpty: isEmpty,
          builder: (context, data) => Text(data),
        ),
      ),
    );
  }

  testWidgets('shows LoadingIndicator while loading', (tester) async {
    await tester.pumpWidget(pumpableTree(value: const AsyncValue.loading()));
    expect(find.byType(LoadingIndicator), findsOneWidget);
  });

  testWidgets('shows the builder content on data', (tester) async {
    await tester.pumpWidget(pumpableTree(value: const AsyncValue.data('hello')));
    expect(find.text('hello'), findsOneWidget);
  });

  testWidgets('shows EmptyStateWidget when isEmpty callback says so', (tester) async {
    await tester.pumpWidget(
      pumpableTree(value: const AsyncValue.data(''), isEmpty: (v) => v.isEmpty),
    );
    expect(find.byType(EmptyStateWidget), findsOneWidget);
  });

  testWidgets('shows ErrorStateWidget with mapped message on Failure errors', (tester) async {
    await tester.pumpWidget(
      pumpableTree(
        value: AsyncValue.error(const ServerFailure('boom'), StackTrace.current),
      ),
    );
    expect(find.byType(ErrorStateWidget), findsOneWidget);
    // ServerFailure maps to a fixed generic message, not the raw failure text.
    expect(find.text('Something went wrong on our end. Please try again.'), findsOneWidget);
  });
}
