import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../../core/shared/presentation/usecase/execute_usecase.dart';
import '../../../auth_providers.dart';
import '../../../domain/entities/signin_params.dart';
import 'signin_state.dart';

part 'signin_provider.g.dart';

/// Riverpod equivalent of the Bloc-sibling `SignInBloc` — form state plus
/// submission, autoDisposed with the screen (fresh instance each visit,
/// matching the old `sl.registerFactory<SignInBloc>()` semantics).
@riverpod
class SigninController extends _$SigninController {
  @override
  SignInFormState build() => const SignInFormState();

  void emailChanged(String email) => state = state.copyWith(email: email);
  void passwordChanged(String password) => state = state.copyWith(password: password);

  Future<void> submit() async {
    state = state.copyWith(submission: const AsyncValue.loading());
    final usecase = ref.read(signInUsecaseProvider);
    final result = await executeUsecase(
      () => usecase(SignInParams(uid: state.email, password: state.password)),
    );
    state = state.copyWith(submission: result);
  }
}
