import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app_exports.dart';
import '../cubit/splash_cubit.dart';
import '../cubit/splash_state.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SplashCubit>()..checkAuthStatus(),
      child: BlocListener<SplashCubit, SplashState>(
        listener: (context, state) {
          if (state is SplashAuthenticated) {
            context.goNamed(RouteNames.signin); // Replace with home route when added
          } else if (state is SplashUnauthenticated) {
            context.goNamed(RouteNames.signin);
          }
        },
        child: const Scaffold(body: Center(child: AppLogo())),
      ),
    );
  }
}
