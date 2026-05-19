import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'auth_interceptor.dart';
import 'prints.dart';

Dio getDio() {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    ),
  );

  dio.httpClientAdapter = IOHttpClientAdapter(
    createHttpClient: () {
      final client = HttpClient();
      client.idleTimeout = const Duration(seconds: 10);
      client.connectionTimeout = const Duration(seconds: 30);
      return client;
    },
  );

  // Auth: injects Bearer token on every request, handles 401 globally
  dio.interceptors.add(AuthInterceptor());

  // Logging
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        printValue(tag: 'API URL:', '${options.uri}');
        printValue(tag: 'HEADER:', options.headers);
        try {
          printValue(tag: 'REQUEST BODY:', jsonEncode(options.data));
        } catch (_) {}
        handler.next(options);
      },
      onResponse: (response, handler) {
        printValue(tag: 'API RESPONSE:', response.data);
        handler.next(response);
      },
      onError: (e, handler) {
        printValue(tag: 'STATUS CODE:', '${e.response?.statusCode ?? ""}');
        printValue(tag: 'ERROR DATA:', '${e.response?.data ?? ""}');
        handler.next(e);
      },
    ),
  );

  return dio;
}
