

import '../../networks/networks_exports.dart';

abstract class BaseRemoteDatasource {
  final DioHelper dioHelper;

  const BaseRemoteDatasource({required this.dioHelper});

  Future<T> post<T>({
    required String url,
    required Map<String, dynamic> body,
    required T Function(dynamic json) parser,
  }) async {
    try {
      final response = await dioHelper.postApi(url: url, requestBody: body);
      return parser(response);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(e.toString());
    }
  }

  Future<List<T>> postList<T>({
    required String url,
    required Map<String, dynamic> body,
    required T Function(dynamic json) parser,
  }) async {
    try {
      final response = await dioHelper.postApi(url: url, requestBody: body);
      return (response as List).map((json) => parser(json)).toList();
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(e.toString());
    }
  }

  Future<T> get<T>({
    required String url,
    required T Function(dynamic json) parser,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await dioHelper.getApi(
        url: url,
        queryParameters: queryParameters,
      );
      return parser(response);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(e.toString());
    }
  }

  Future<List<T>> getList<T>({
    required String url,
    required T Function(dynamic json) parser,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await dioHelper.getApi(
        url: url,
        queryParameters: queryParameters,
      );
      return (response as List).map((json) => parser(json)).toList();
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(e.toString());
    }
  }

  Future<T> put<T>({
    required String url,
    required Map<String, dynamic> body,
    required T Function(dynamic json) parser,
  }) async {
    try {
      final response = await dioHelper.putApi(url: url, requestBody: body);
      return parser(response);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(e.toString());
    }
  }

  Future<List<T>> putList<T>({
    required String url,
    required Map<String, dynamic> body,
    required T Function(dynamic json) parser,
  }) async {
    try {
      final response = await dioHelper.putApi(url: url, requestBody: body);
      return (response as List).map((json) => parser(json)).toList();
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(e.toString());
    }
  }

  Future<T> patch<T>({
    required String url,
    required Map<String, dynamic> body,
    required T Function(dynamic json) parser,
  }) async {
    try {
      final response = await dioHelper.patchApi(url: url, requestBody: body);
      return parser(response);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(e.toString());
    }
  }

  Future<T> delete<T>({
    required String url,
    required T Function(dynamic json) parser,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await dioHelper.deleteApi(
        url: url,
        queryParameters: queryParameters,
      );
      return parser(response);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(e.toString());
    }
  }

  Future<List<T>> deleteList<T>({
    required String url,
    required T Function(dynamic json) parser,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await dioHelper.deleteApi(
        url: url,
        queryParameters: queryParameters,
      );
      return (response as List).map((json) => parser(json)).toList();
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(e.toString());
    }
  }
}
