import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../shared/domain/failures/failure.dart';
import '../utils/failure_mapper.dart';
import 'empty_state_widget.dart';
import 'error_state_widget.dart';
import 'loading_indicator.dart';

/// Collapses the loading/empty/error/data branching every screen was
/// hand-rolling around an `AsyncValue<T>` into one declarative widget —
/// the Riverpod equivalent of this template's Bloc-sibling `ApiStatusBuilder`.
///
/// ```dart
/// Consumer(
///   builder: (context, ref, _) => AsyncValueWidget<ProductEntity>(
///     value: ref.watch(productProvider),
///     onRetry: () => ref.invalidate(productProvider),
///     builder: (context, product) => Text(product.name),
///   ),
/// )
/// ```
class AsyncValueWidget<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(BuildContext context, T data) builder;

  /// Return true to treat [data] as empty (e.g. an empty list, or a
  /// nullable `T` that resolved to `null`).
  final bool Function(T data)? isEmpty;

  final Widget? loadingWidget;
  final Widget? emptyWidget;
  final VoidCallback? onRetry;

  const AsyncValueWidget({
    super.key,
    required this.value,
    required this.builder,
    this.isEmpty,
    this.loadingWidget,
    this.emptyWidget,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => loadingWidget ?? const LoadingIndicator(),
      error: (error, stackTrace) => ErrorStateWidget(
        message: error is Failure
            ? AppFailureMapper.map(error).message
            : 'Something went wrong',
        onRetry: onRetry,
      ),
      data: (data) {
        if (isEmpty?.call(data) ?? false) {
          return emptyWidget ?? const EmptyStateWidget();
        }
        return builder(context, data);
      },
    );
  }
}
