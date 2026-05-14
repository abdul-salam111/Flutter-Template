import '../../../../../core/shared/shared_exports.dart';
import 'signin_event.dart';
import 'signin_state.dart';
import '../../../domain/usecases/signin_usecase.dart';
import '../../../data/models/request_models/login_user_by_id/login_user_by_id.dart';

class SignInBloc extends Bloc<SignInEvent, SignInState>
    with UsecaseExecuterMixin {
  final SignInUsecase signinUsecase;

  SignInBloc({required this.signinUsecase}) : super(const SignInState()) {
    on<SignInSubmitted>(_onSignInSubmitted);
    on<EmailChangedEvent>(
      (event, emit) => emit(state.copyWith(email: event.email)),
    );
    on<PasswordChangedEvent>(
      (event, emit) => emit(state.copyWith(password: event.password)),
    );
  }

  Future<void> _onSignInSubmitted(
    SignInSubmitted event,
    Emitter<SignInState> emit,
  ) async {
    await executeUsecase(
      emit: emit,
      currentState: state,
      usecase: () => signinUsecase.call(
        LoginUserById(uid: state.email, password: state.password),
      ),
      stateBuilder: (status, {data, error}) =>
          state.copyWith(apiStatus: status, signinEntity: data, message: error),
    );
  }
}
