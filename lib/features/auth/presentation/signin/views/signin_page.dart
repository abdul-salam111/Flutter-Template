import 'package:flutter/material.dart';
import '../../../../core/di/di_exports.dart';
import '../../../../core/theme/theme_exports.dart';
import '../../../../core/utils/utils_exports.dart';
import '../../../../core/widgets/widgets_exports.dart';
import '../viewmodels/auth_viewmodel.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _userEmailController = TextEditingController();
  final _passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  @override
  void dispose() {
    super.dispose();
    _userEmailController.dispose();
    _passwordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => sl<AuthViewModel>(),
      child: UnfocusWrapper(
        child: Scaffold(
          body: Stack(
            children: [
              Form(
                key: formKey,
                child: Padding(
                  padding: .all(12),
                  child: ListView(
                    children: [
                      heightBox(context.screenHeight * 0.05),
                      AppLogo(),
                      heightBox(context.screenHeight * 0.05),
                      CustomTextFormField(
                        prefixIcon: Iconsax.sms,
                        hintText: "Enter your email",
                        controller: _userEmailController,
                        label: "Email",
                        validator: Validator.validateEmail,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      heightBox(20),
                      CustomTextFormField(
                        hintText: "Enter your Password",
                        prefixIcon: Iconsax.lock,
                        controller: _passwordController,
                        obscureText: true,
                        label: "Password",
                        validator: Validator.validatePassword,
                        keyboardType: TextInputType.visiblePassword,
                      ),
                      heightBox(40),
                      Consumer<AuthViewModel>(
                        builder: (context, vm, _) {
                          return CustomButton(
                            radius: 10,
                            onPressed: vm.isLoading
                                ? null
                                : () => vm.signin(
                                    _userEmailController.text,
                                    _passwordController.text,
                                  ),
                            isLoading: vm.isLoading,
                            text: "Sign In",
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: SafeArea(
                  child: Consumer<ThemeController>(
                    builder: (context, themeController, _) {
                      return IconButton(
                        tooltip: 'Toggle theme',
                        icon: Icon(
                          themeController.isDarkMode
                              ? Iconsax.sun_1
                              : Iconsax.moon,
                        ),
                        onPressed: () => themeController.toggleTheme(context),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
