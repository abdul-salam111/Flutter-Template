import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/widgets_exports.dart';
import '../../../../routes/route_names.dart';
import '../providers/splash_provider.dart';

class SplashView extends ConsumerWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(splashControllerProvider, (previous, next) {
      // Both authenticated and unauthenticated currently land on signin —
      // uncomment the branch once a home route exists.
      next.whenData((_) => context.goNamed(RouteNames.signin));
    });

    return const Scaffold(body: Center(child: AppLogo()));
  }
}
