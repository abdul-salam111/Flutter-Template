import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/utils/utils_exports.dart';
import '../../../../../core/widgets/widgets_exports.dart';
import '../../../auth_exports.dart';

class SignupView extends GetView<SignupViewModel> {
  const SignupView({super.key});

  @override
  Widget build(BuildContext context) {
    return UnfocusWrapper(
      child: Scaffold(
        appBar: AppBar(title: const Text('Signup')),
        body: Center(
          child: Obx(
            () => CustomButton(
              text: 'Perform Action',
              onPressed: controller.performAction,
              isLoading: controller.isLoading.value,
            ),
          ),
        ).withPadding(const EdgeInsets.all(16)),
      ),
    );
  }
}
