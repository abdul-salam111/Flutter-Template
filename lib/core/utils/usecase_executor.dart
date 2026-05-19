import 'package:fpdart/fpdart.dart';
import 'package:get/get.dart';
import '../error/failures.dart';
import 'apptoast_utils.dart';

/// Executes a use case and handles success/error/loading state.
/// Lives in utils (presentation-adjacent), NOT in domain.
Future<void> executeUseCase<T>({
  required Future<Either<Failure, T>> Function() useCase,
  required Function(T data) onSuccess,
  Function(Failure error)? onError,
  RxBool? loadingState,
  bool showError = true,
}) async {
  loadingState?.value = true;
  try {
    final result = await useCase();
    result.fold(
      (failure) {
        if (showError) AppToastsUtils.showErrorTop(failure.message);
        onError?.call(failure);
      },
      onSuccess,
    );
  } finally {
    loadingState?.value = false;
  }
}
