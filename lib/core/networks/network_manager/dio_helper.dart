import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import '../exceptions/app_exceptions.dart';

class DioHelper {
  final Dio dio;

  DioHelper(this.dio);

  Options get _jsonOptions => Options(
        receiveDataWhenStatusError: true,
        contentType: 'application/json',
        responseType: ResponseType.json,
      );

  // ── GET ──────────────────────────────────────────────────────────────────

  Future<dynamic> getApi({
    required String url,
    Map<String, dynamic>? queryParameters,
    Object? requestBody,
  }) async {
    try {
      final response = await dio.get(
        url,
        queryParameters: queryParameters,
        data: requestBody,
        options: _jsonOptions,
      );
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    } catch (e) {
      throw FetchDataException(e.toString());
    }
  }

  // ── POST ─────────────────────────────────────────────────────────────────

  Future<dynamic> postApi({
    required String url,
    Object? requestBody,
  }) async {
    try {
      final response = await dio.post(
        url,
        data: requestBody,
        options: _jsonOptions,
      );
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    } catch (e) {
      throw FetchDataException(e.toString());
    }
  }

  // ── PUT ──────────────────────────────────────────────────────────────────

  Future<dynamic> putApi({
    required String url,
    Object? requestBody,
  }) async {
    try {
      final response = await dio.put(
        url,
        data: requestBody,
        options: _jsonOptions,
      );
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    } catch (e) {
      throw FetchDataException(e.toString());
    }
  }

  // ── PATCH ────────────────────────────────────────────────────────────────

  Future<dynamic> patchApi({
    required String url,
    Object? requestBody,
  }) async {
    try {
      final response = await dio.patch(
        url,
        data: requestBody,
        options: _jsonOptions,
      );
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    } catch (e) {
      throw FetchDataException(e.toString());
    }
  }

  // ── DELETE ───────────────────────────────────────────────────────────────

  Future<dynamic> deleteApi({
    required String url,
    Map<String, dynamic>? queryParameters,
    Object? requestBody,
  }) async {
    try {
      final response = await dio.delete(
        url,
        queryParameters: queryParameters,
        data: requestBody,
        options: _jsonOptions,
      );
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    } catch (e) {
      throw FetchDataException(e.toString());
    }
  }

  // ── MULTIPART ────────────────────────────────────────────────────────────

  Future<dynamic> sendMultipartRequest({
    required String url,
    Map<String, dynamic>? fields,
    List<FileUploadModel>? files,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final formData = FormData();

      fields?.forEach((key, value) {
        formData.fields.add(MapEntry(key, value.toString()));
      });

      if (files != null) {
        for (final fileModel in files) {
          final file = File(fileModel.filePath);
          if (!await file.exists()) {
            throw FetchDataException('File not found: ${fileModel.filePath}');
          }
          final fileName = fileModel.fileName ?? file.path.split('/').last;
          formData.files.add(
            MapEntry(
              fileModel.fieldName,
              await MultipartFile.fromFile(
                file.path,
                filename: fileName,
                contentType: fileModel.contentType,
              ),
            ),
          );
        }
      }

      final response = await dio.post(
        url,
        data: formData,
        onSendProgress: onSendProgress,
      );
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    } catch (e) {
      throw FetchDataException(e.toString());
    }
  }

  Future<dynamic> uploadSingleFile({
    required String url,
    required String fieldName,
    required String filePath,
    Map<String, dynamic>? additionalFields,
    ProgressCallback? onSendProgress,
  }) {
    return sendMultipartRequest(
      url: url,
      fields: additionalFields,
      files: [FileUploadModel(fieldName: fieldName, filePath: filePath)],
      onSendProgress: onSendProgress,
    );
  }

  Future<dynamic> uploadMultipleFiles({
    required String url,
    required String fieldName,
    required List<String> filePaths,
    Map<String, dynamic>? additionalFields,
    ProgressCallback? onSendProgress,
  }) {
    return sendMultipartRequest(
      url: url,
      fields: additionalFields,
      files: filePaths
          .map((p) => FileUploadModel(fieldName: fieldName, filePath: p))
          .toList(),
      onSendProgress: onSendProgress,
    );
  }

  // ── ERROR HANDLING ───────────────────────────────────────────────────────

  void _handleDioError(DioException error) {
    final statusCode = error.response?.statusCode;

    if (statusCode != null) {
      final msg = _extractErrorMessage(error.response);
      switch (statusCode) {
        case 400: throw BadRequestException(msg ?? 'Bad request');
        case 401: throw UnauthorizedException(msg ?? 'Unauthorized');
        case 403: throw ForbiddenException(msg ?? 'Access forbidden');
        case 404: throw NotFoundException(msg ?? 'Resource not found');
        case 405: throw MethodNotAllowedException(msg ?? 'Method not allowed');
        case 408: throw RequestTimeoutException(msg ?? 'Request timeout');
        case 422: throw InvalidInputException(msg ?? 'Invalid input');
        case 429: throw TooManyRequestsException(msg ?? 'Too many requests');
        case 500: throw InternalServerErrorException(msg ?? 'Internal server error');
        case 502: throw InternalServerErrorException(msg ?? 'Bad gateway');
        case 503: throw ServiceUnavailableException(msg ?? 'Service unavailable');
        case 504: throw RequestTimeoutException(msg ?? 'Gateway timeout');
        default:
          if (statusCode >= 400 && statusCode < 500) {
            throw BadRequestException(msg ?? 'Client error: $statusCode');
          }
          throw InternalServerErrorException(msg ?? 'Server error: $statusCode');
      }
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        throw RequestTimeoutException(error.message ?? 'Request timeout');
      case DioExceptionType.cancel:
        throw FetchDataException('Request cancelled');
      case DioExceptionType.connectionError:
        throw NoInternetException(error.message ?? 'No internet connection');
      case DioExceptionType.badCertificate:
        throw BadRequestException(error.message ?? 'SSL certificate error');
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        throw FetchDataException(error.message ?? 'Unknown error');
    }
  }

  String? _extractErrorMessage(Response? response) {
    if (response?.data == null) return null;
    try {
      final data = response!.data;
      if (data is Map) {
        return data['message'] as String? ??
            data['error'] as String? ??
            data['msg'] as String? ??
            data['detail'] as String? ??
            data['errorMessage'] as String?;
      }
      if (data is String) return data;
    } catch (_) {}
    return null;
  }
}

class FileUploadModel {
  final String fieldName;
  final String filePath;
  final String? fileName;
  final MediaType? contentType;

  const FileUploadModel({
    required this.fieldName,
    required this.filePath,
    this.fileName,
    this.contentType,
  });
}
