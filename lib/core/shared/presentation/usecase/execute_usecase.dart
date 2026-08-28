import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart' hide State;
import '../../domain/failures/failure.dart';

/// Riverpod equivalent of the sibling branches' `executeUsecase` —
/// call a usecase and fold its `Either<Failure, T>` result into an
/// `AsyncValue<T>` a `Notifier`/`AsyncNotifier` can assign directly to
/// `state`.
///
/// ```dart
/// Future<void> submit() async {
///   state = state.copyWith(submission: const AsyncValue.loading());
///   final result = await executeUsecase(() => _usecase(params));
///   state = state.copyWith(submission: result);
/// }
/// ```
///
/// On failure, the `Failure` itself becomes the `AsyncValue`'s error —
/// listeners can pattern-match on it (e.g. via `AppFailureMapper`) the same
/// way the Bloc siblings match on `state.failure`.
Future<AsyncValue<T>> executeUsecase<T>(
  Future<Either<Failure, T>> Function() usecase,
) async {
  final result = await usecase();
  return result.fold(
    (failure) => AsyncValue<T>.error(failure, StackTrace.current),
    (data) => AsyncValue<T>.data(data),
  );
}
