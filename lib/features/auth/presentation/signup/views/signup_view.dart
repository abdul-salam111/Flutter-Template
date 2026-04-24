import 'package:flutter/material.dart';
import '../../../../../app_exports.dart';

/// Public entry point for the Signup screen.
/// Provides [SignupBloc] to the subtree; delegates UI to [_SignupBody].
class SignupView extends StatelessWidget {
  const SignupView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SignupBloc>(),
      child: const _SignupBody(),
    );
  }
}

/// Private body — owns [GlobalKey<FormState>] which must survive rebuilds.
class _SignupBody extends StatefulWidget {
  const _SignupBody();

  @override
  State<_SignupBody> createState() => _SignupBodyState();
}

class _SignupBodyState extends State<_SignupBody> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignupBloc, SignupState>(
      listener: (context, state) {
        if (state.apiStatus == ApiStatus.success) {
          AppToastsUtils.showSuccessTop(context, 'Success!');
        }
        if (state.apiStatus == ApiStatus.failure) {
          AppToastsUtils.showErrorTop(context, state.message.toString());
        }
      },
      builder: (context, state) {
        return UnfocusWrapper(
          child: Scaffold(
            appBar: const CustomAppBar(title: 'Signup'),
            body: Form(
              key: _formKey,
              child: const Center(
                child: Text('Signup View'),
              ),
            ),
          ),
        );
      },
    );
  }
}
