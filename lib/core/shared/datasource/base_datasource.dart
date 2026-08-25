import '../../networks/networks_exports.dart';

abstract class BaseRemoteDatasource {
  final DioHelper dioHelper;

  const BaseRemoteDatasource({required this.dioHelper});

  /// Wraps a raw Dio call so any non-[AppException] error is normalized
  /// into one, matching what `BaseRepository.execute()` expects to catch.
  Future<R> _wrap<R>(Future<R> Function() call) async {
    try {
      return await call();
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(e.toString());
    }
  }

  Future<T> post<T>({
    required String url,
    required Map<String, dynamic> body,
    required T Function(dynamic json) parser,
  }) {
    return _wrap(() async {
      final response = await dioHelper.postApi(url: url, requestBody: body);
      return parser(response);
    });
  }

  Future<List<T>> postList<T>({
    required String url,
    required Map<String, dynamic> body,
    required T Function(dynamic json) parser,
  }) {
    return _wrap(() async {
      final response = await dioHelper.postApi(url: url, requestBody: body);
      return (response as List).map((json) => parser(json)).toList();
    });
  }

  Future<T> get<T>({
    required String url,
    required T Function(dynamic json) parser,
    Map<String, dynamic>? queryParameters,
  }) {
    return _wrap(() async {
      final response = await dioHelper.getApi(
        url: url,
        queryParameters: queryParameters,
      );
      return parser(response);
    });
  }

  Future<List<T>> getList<T>({
    required String url,
    required T Function(dynamic json) parser,
    Map<String, dynamic>? queryParameters,
  }) {
    return _wrap(() async {
      final response = await dioHelper.getApi(
        url: url,
        queryParameters: queryParameters,
      );
      return (response as List).map((json) => parser(json)).toList();
    });
  }

  Future<T> put<T>({
    required String url,
    required Map<String, dynamic> body,
    required T Function(dynamic json) parser,
  }) {
    return _wrap(() async {
      final response = await dioHelper.putApi(url: url, requestBody: body);
      return parser(response);
    });
  }

  Future<List<T>> putList<T>({
    required String url,
    required Map<String, dynamic> body,
    required T Function(dynamic json) parser,
  }) {
    return _wrap(() async {
      final response = await dioHelper.putApi(url: url, requestBody: body);
      return (response as List).map((json) => parser(json)).toList();
    });
  }

  Future<T> patch<T>({
    required String url,
    required Map<String, dynamic> body,
    required T Function(dynamic json) parser,
  }) {
    return _wrap(() async {
      final response = await dioHelper.patchApi(url: url, requestBody: body);
      return parser(response);
    });
  }

  Future<T> delete<T>({
    required String url,
    required T Function(dynamic json) parser,
    Map<String, dynamic>? queryParameters,
  }) {
    return _wrap(() async {
      final response = await dioHelper.deleteApi(
        url: url,
        queryParameters: queryParameters,
      );
      return parser(response);
    });
  }

  Future<List<T>> deleteList<T>({
    required String url,
    required T Function(dynamic json) parser,
    Map<String, dynamic>? queryParameters,
  }) {
    return _wrap(() async {
      final response = await dioHelper.deleteApi(
        url: url,
        queryParameters: queryParameters,
      );
      return (response as List).map((json) => parser(json)).toList();
    });
  }
}
