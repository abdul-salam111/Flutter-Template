import 'package:flutter/material.dart';

import '../../core/services/services_exports.dart';
import '../../core/widgets/app_logo.dart';


class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  late final SplashServices splashServices;
  @override
  void initState() {
    super.initState();
    splashServices = SplashServices();
    splashServices.isLoggedIn();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: AppLogo()));
  }
}
