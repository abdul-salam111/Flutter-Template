import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../services/session_manager.dart';
import '../../../routes/route_names.dart';

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = SessionController.instance.currentSession.accessToken;
    if (token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      SessionController.instance
          .clearSession()
          .then((_) => Get.offAllNamed(RouteNames.signin));
    }
    handler.next(err);
  }
}
