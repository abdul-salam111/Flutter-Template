import 'package:flutter/material.dart';
import '../../../../../core/shared/shared_exports.dart';
import '../../../../../core/widgets/widgets_exports.dart';
import '../../../../../core/utils/utils_exports.dart';
import '../../../../../routes/routes_exports.dart';
import '../providers/signup_provider.dart';
import '../providers/signup_state.dart';

/// Public entry point for the Sign-Up screen.
class SignUpView extends StatelessWidget {
  const SignUpView({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SignUpBody();
  }
}

/// Owns the [GlobalKey<FormState>], which must survive rebuilds, hence
/// [ConsumerStatefulWidget] is appropriate here.
class _SignUpBody extends ConsumerStatefulWidget {
  const _SignUpBody();

  @override
  ConsumerState<_SignUpBody> createState() => _SignUpBodyState();
}

class _SignUpBodyState extends ConsumerState<_SignUpBody> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    ref.listen<SignupFormState>(signupControllerProvider, (previous, next) {
      final submission = next.submission;
      if (submission == null || submission == previous?.submission) return;

      submission.when(
        loading: () {},
        data: (_) {
          AppToastsUtils.showSuccessTop(
            context,
            context.l10n.youHaveSignedUpSuccessfully,
          );
          context.go(RoutePaths.signin);
        },
        error: (error, stackTrace) {
          if (error is! Failure) return;
          final mapped = AppFailureMapper.map(error);
          switch (mapped.display) {
            case ErrorDisplay.dialog:
              showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(context.l10n.signUp),
                  content: Text(mapped.message),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            case ErrorDisplay.toast:
            case ErrorDisplay.inline:
            case ErrorDisplay.fullScreen:
              AppToastsUtils.showErrorTop(context, mapped.message);
          }
        },
      );
    });

    final isLoading = ref.watch(
      signupControllerProvider.select((s) => s.submission?.isLoading ?? false),
    );

    return UnfocusWrapper(
      child: Scaffold(
        appBar: CustomAppBar(title: context.l10n.signUp),
        body: Center(
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                const AppLogo(),
                heightBox(context.screenHeight * 0.08),
                Consumer(
                  builder: (context, ref, _) {
                    ref.watch(signupControllerProvider.select((s) => s.name));
                    return CustomTextFormField(
                      prefixIcon: Iconsax.user,
                      label: context.l10n.name,
                      keyboardType: TextInputType.name,
                      hintText: context.l10n.enterYourName,
                      validator: Validator.validateName,
                      onChanged: (name) =>
                          ref.read(signupControllerProvider.notifier).nameChanged(name),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Consumer(
                  builder: (context, ref, _) {
                    ref.watch(signupControllerProvider.select((s) => s.email));
                    return CustomTextFormField(
                      prefixIcon: Iconsax.sms,
                      label: context.l10n.email,
                      keyboardType: TextInputType.emailAddress,
                      hintText: context.l10n.enterYourEmail,
                      validator: Validator.validateEmail,
                      onChanged: (email) =>
                          ref.read(signupControllerProvider.notifier).emailChanged(email),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Consumer(
                  builder: (context, ref, _) {
                    ref.watch(signupControllerProvider.select((s) => s.password));
                    return CustomTextFormField(
                      onChanged: (password) => ref
                          .read(signupControllerProvider.notifier)
                          .passwordChanged(password),
                      obscureText: true,
                      prefixIcon: Iconsax.lock,
                      label: context.l10n.password,
                      hintText: context.l10n.enterYourPassword,
                      keyboardType: TextInputType.visiblePassword,
                      validator: Validator.validatePassword,
                    );
                  },
                ),
                const SizedBox(height: 16),
                Consumer(
                  builder: (context, ref, _) {
                    final password = ref.watch(
                      signupControllerProvider.select((s) => s.password),
                    );
                    ref.watch(signupControllerProvider.select((s) => s.confirmPassword));
                    return CustomTextFormField(
                      onChanged: (confirmPassword) => ref
                          .read(signupControllerProvider.notifier)
                          .confirmPasswordChanged(confirmPassword),
                      obscureText: true,
                      prefixIcon: Iconsax.lock,
                      label: context.l10n.confirmPassword,
                      hintText: context.l10n.enterYourConfirmPassword,
                      keyboardType: TextInputType.visiblePassword,
                      validator: (value) => Validator.validatePasswordMatch(value, password),
                    );
                  },
                ),
                heightBox(context.screenHeight * 0.05),
                CustomButton(
                  isLoading: isLoading,
                  label: context.l10n.signUpBtn,
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      ref.read(signupControllerProvider.notifier).submit();
                    }
                  },
                  radius: 10,
                ),
                heightBox(16),
                CustomButton.text(
                  label: context.l10n.alreadyHaveAnAccount,
                  onPressed: () => context.go(RoutePaths.signin),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
