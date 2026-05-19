import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/services/services_exports.dart';
import '../../../../../core/shared/shared_exports.dart';
import '../../../auth_exports.dart';

class SigninViewModel extends GetxController {
  final SigninUsecase signinUsecase;

  SigninViewModel({required this.signinUsecase});

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final Rx<UserSession?> session = Rx(null);
  final RxBool isLoading = false.obs;

  Future<void> signinUserById() async {
    await executeUseCase(
      useCase: () => signinUsecase.call(
        LoginUserById(
          uid: emailController.text.trim(),
          password: passwordController.text.trim(),
        ),
      ),
      loadingState: isLoading,
      onSuccess: (result) async {
        session.value = result;
        await SessionController.instance.saveSession(result);
      },
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
