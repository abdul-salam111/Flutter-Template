import '../../../../../app_exports.dart';

class SignupBloc extends Bloc<SignupEvent, SignupState>
    with UsecaseExecuterMixin {
  // TODO: Inject required usecases here
  // final SomeUsecase someUsecase;

  SignupBloc(/*{required this.someUsecase}*/)
      : super(const SignupState()) {
    // on<SignupSubmitted>(_onSignupSubmitted);
  }

  // Future<void> _onSignupSubmitted(
  //   SignupSubmitted event,
  //   Emitter<SignupState> emit,
  // ) async {
  //   await executeUsecase(
  //     emit: emit,
  //     currentState: state,
  //     usecase: () => someUsecase(NoParams()),
  //     stateBuilder: (status, {data, error}) =>
  //         state.copyWith(apiStatus: status, data: data, message: error),
  //   );
  // }
}
