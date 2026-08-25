import 'package:get/get.dart';
import '../../../auth_exports.dart';

class SignupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SignupViewModel>(
      () => SignupViewModel(),
    );
  }
}
