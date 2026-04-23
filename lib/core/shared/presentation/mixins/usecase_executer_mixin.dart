import 'package:flutter_template/app_exports.dart';

mixin UsecaseExecuterMixin<Event, State> on Bloc<Event, State> {
  Future<void> executeUsecase<T>({
    required Emitter<State> emit,
    required State currentState,
    required Future<Either<Failure, T>> Function() usecase,
    required State Function(ApiStatus status, {T? data, String? error})
        stateBuilder,
  }) async {
    emit(stateBuilder(ApiStatus.loading));
    final result = await usecase();
    result.fold(
      (failure) => emit(stateBuilder(ApiStatus.failure, error: failure.message)),
      (data) => emit(stateBuilder(ApiStatus.success, data: data)),
    );
  }
}
