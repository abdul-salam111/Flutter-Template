import 'package:flutter/material.dart';
import '../../../../../core/shared/shared_exports.dart';
import '../../../../../core/widgets/widgets_exports.dart';
import '../../../../../core/utils/utils_exports.dart';
import '../../../../../routes/routes_exports.dart';
import '../providers/signin_provider.dart';
import '../providers/signin_state.dart';

/// Public entry point for the Sign-In screen.
class SignInView extends StatelessWidget {
  const SignInView({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SignInBody();
  }
}

/// Owns the [GlobalKey<FormState>], which must survive rebuilds, hence
/// [ConsumerStatefulWidget] is appropriate here.
class _SignInBody extends ConsumerStatefulWidget {
  const _SignInBody();

  @override
  ConsumerState<_SignInBody> createState() => _SignInBodyState();
}

class _SignInBodyState extends ConsumerState<_SignInBody> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    ref.listen<SignInFormState>(signinControllerProvider, (previous, next) {
      final submission = next.submission;
      if (submission == null || submission == previous?.submission) return;

      submission.when(
        loading: () {},
        data: (_) {
          AppToastsUtils.showSuccessTop(
            context,
            context.l10n.youHaveLoggedInSuccessfully,
          );
        },
        error: (error, stackTrace) {
          if (error is! Failure) return;
          final mapped = AppFailureMapper.map(error);
          switch (mapped.display) {
            case ErrorDisplay.dialog:
              showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(context.l10n.signIn),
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
      signinControllerProvider.select((s) => s.submission?.isLoading ?? false),
    );

    return UnfocusWrapper(
      child: Scaffold(
        appBar: CustomAppBar(title: context.l10n.signIn),
        body: Center(
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                const AppLogo(),
                heightBox(context.screenHeight * 0.1),
                Consumer(
                  builder: (context, ref, _) {
                    ref.watch(signinControllerProvider.select((s) => s.email));
                    return CustomTextFormField(
                      prefixIcon: Iconsax.sms,
                      label: context.l10n.email,
                      keyboardType: TextInputType.emailAddress,
                      hintText: context.l10n.enterYourEmail,
                      onChanged: (email) =>
                          ref.read(signinControllerProvider.notifier).emailChanged(email),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Consumer(
                  builder: (context, ref, _) {
                    ref.watch(signinControllerProvider.select((s) => s.password));
                    return CustomTextFormField(
                      onChanged: (password) => ref
                          .read(signinControllerProvider.notifier)
                          .passwordChanged(password),
                      obscureText: true,
                      prefixIcon: Iconsax.lock,
                      label: context.l10n.password,
                      hintText: context.l10n.enterYourPassword,
                      keyboardType: TextInputType.visiblePassword,
                    );
                  },
                ),
                heightBox(context.screenHeight * 0.05),
                CustomButton(
                  isLoading: isLoading,
                  label: context.l10n.signInBtn,
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      ref.read(signinControllerProvider.notifier).submit();
                    }
                  },
                  radius: 10,
                ),
                heightBox(16),
                CustomButton.text(
                  label: context.l10n.dontHaveAnAccount,
                  onPressed: () => context.go(RoutePaths.signup),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
