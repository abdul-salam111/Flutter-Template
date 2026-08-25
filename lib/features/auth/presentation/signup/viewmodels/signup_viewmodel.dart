import 'package:get/get.dart';
import '../../../auth_exports.dart';

class SignupViewModel extends GetxController {
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize here
  }

  Future<void> performAction() async {
    // TODO: inject and call the relevant usecase via executeUseCase()
  }

  @override
  void onClose() {
    super.onClose();
  }
}
