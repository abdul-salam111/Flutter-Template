import 'package:dio/dio.dart';
import 'package:flutter_template/core/networks/network_manager/injection_container.dart';
import 'package:get/get.dart';
import './services/session_manager.dart';
import './theme/theme_controller.dart';
import 'networks/network_manager/dio_helper.dart';
import 'utils/file_picker.dart';

class AppBindings extends Bindings {
  @override
  Future<void> dependencies() async {
    Get.put<Dio>(getDio(), permanent: true);
    Get.put(DioHelper(Get.find()), permanent: true);

    Get.put(SessionController(), permanent: true);

    final themeController = Get.put(ThemeController(), permanent: true);
    await themeController.loadTheme();

    Get.lazyPut(() => FilePickerController(), fenix: true);
  }
}
