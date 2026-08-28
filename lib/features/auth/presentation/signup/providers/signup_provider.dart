import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../../core/shared/presentation/usecase/execute_usecase.dart';
import '../../../auth_providers.dart';
import '../../../domain/entities/signup_params.dart';
import 'signup_state.dart';

part 'signup_provider.g.dart';

/// Riverpod equivalent of the Bloc-sibling `SignupBloc`.
@riverpod
class SignupController extends _$SignupController {
  @override
  SignupFormState build() => const SignupFormState();

  void nameChanged(String name) => state = state.copyWith(name: name);
  void emailChanged(String email) => state = state.copyWith(email: email);
  void passwordChanged(String password) => state = state.copyWith(password: password);
  void confirmPasswordChanged(String confirmPassword) =>
      state = state.copyWith(confirmPassword: confirmPassword);

  Future<void> submit() async {
    state = state.copyWith(submission: const AsyncValue.loading());
    final usecase = ref.read(signupUsecaseProvider);
    final result = await executeUsecase(
      () => usecase(
        SignupParams(name: state.name, email: state.email, password: state.password),
      ),
    );
    state = state.copyWith(submission: result);
  }
}
