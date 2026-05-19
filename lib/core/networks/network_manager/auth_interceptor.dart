import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../local_storage/storage.dart';
import '../../services/session_manager.dart';
import '../../../routes/route_names.dart';

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await storage.userToken;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      await SessionController.instance.clearSession();
      Get.offAllNamed(RouteNames.signin);
    }
    handler.next(err);
  }
}
