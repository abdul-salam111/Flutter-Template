import 'package:flutter/material.dart';
import '../../app_exports.dart';
import 'cubit/splash_cubit.dart';
import 'cubit/splash_state.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    context.read<SplashCubit>().checkAuthStatus();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state is SplashAuthenticated) {
          context.goNamed(RouteNames.signin); // Replace with home route when added
        } else if (state is SplashUnauthenticated) {
          context.goNamed(RouteNames.signin);
        }
      },
      child: const Scaffold(body: Center(child: AppLogo())),
    );
  }
}
