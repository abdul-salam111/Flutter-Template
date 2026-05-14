import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import '../exceptions/app_exceptions.dart';

class DioHelper {
  final Dio dio;

  DioHelper({required this.dio});

  Options get options => Options(
    receiveDataWhenStatusError: true,
    contentType: "application/json",
    responseType: ResponseType.json,
  );

  Future<dynamic> getApi({
    required String url,
    bool isAuthRequired = false,
    String? authToken,
    Object? requestBody,
    Map<String, dynamic>? queryParameters,
  }) async {
    Options requestOptions = isAuthRequired
        ? options.copyWith(
            headers: {
              ...?options.headers,
              "Authorization": "Bearer $authToken",
            },
          )
        : options;

    try {
      Response response = await dio.get(
        url,
        options: requestOptions,
        data: requestBody,
        queryParameters: queryParameters,
      );
      return response.data;
    } on DioException catch (error) {
      throw _handleDioError(error);
    } catch (error) {
      throw FetchDataException(error.toString());
    }
  }

  Future<dynamic> postApi({
    required String url,
    bool isAuthRequired = false,
    String? authToken,
    Object? requestBody,
  }) async {
    Options requestOptions = isAuthRequired
        ? options.copyWith(
            headers: {
              ...?options.headers,
              "Authorization": "Bearer $authToken",
            },
          )
        : options;

    try {
      Response response = await dio.post(
        url,
        data: requestBody,
        options: requestOptions,
      );
      return response.data;
    } on DioException catch (error) {
      throw _handleDioError(error);
    } catch (error) {
      throw FetchDataException(error.toString());
    }
  }

  Future<dynamic> putApi({
    required String url,
    bool isAuthRequired = false,
    Object? requestBody,
    String? authToken,
  }) async {
    Options requestOptions = isAuthRequired
        ? options.copyWith(
            headers: {
              ...?options.headers,
              "Authorization": "Bearer $authToken",
            },
          )
        : options;

    try {
      Response response = await dio.put(
        url,
        options: requestOptions,
        data: requestBody,
      );
      return response.data;
    } on DioException catch (error) {
      throw _handleDioError(error);
    } catch (error) {
      throw FetchDataException(error.toString());
    }
  }

  Future<dynamic> patchApi({
    required String url,
    bool isAuthRequired = false,
    Object? requestBody,
    String? authToken,
  }) async {
    Options requestOptions = isAuthRequired
        ? options.copyWith(
            headers: {
              ...?options.headers,
              "Authorization": "Bearer $authToken",
            },
          )
        : options;

    try {
      Response response = await dio.patch(
        url,
        options: requestOptions,
        data: requestBody,
      );
      return response.data;
    } on DioException catch (error) {
      throw _handleDioError(error);
    } catch (error) {
      throw FetchDataException(error.toString());
    }
  }

  Future<dynamic> deleteApi({
    required String url,
    bool isAuthRequired = false,
    Object? requestBody,
    String? authToken,
    Map<String, dynamic>? queryParameters,
  }) async {
    Options requestOptions = isAuthRequired
        ? options.copyWith(
            headers: {
              ...?options.headers,
              "Authorization": "Bearer $authToken",
            },
          )
        : options;

    try {
      Response response = await dio.delete(
        url,
        options: requestOptions,
        data: requestBody,
        queryParameters: queryParameters,
      );
      return response.data;
    } on DioException catch (error) {
      throw _handleDioError(error);
    } catch (error) {
      throw FetchDataException(error.toString());
    }
  }

  AppException _handleDioError(DioException error) {
    final statusCode = error.response?.statusCode;

    if (statusCode != null) {
      final errorMessage = _extractErrorMessage(error.response);

      switch (statusCode) {
        case 400:
          return BadRequestException(errorMessage ?? 'Bad request');
        case 401:
          return UnauthorizedException(errorMessage ?? 'Unauthorized access');
        case 403:
          return ForbiddenException(errorMessage ?? 'Access forbidden');
        case 404:
          return NotFoundException(errorMessage ?? 'Resource not found');
        case 405:
          return MethodNotAllowedException(errorMessage ?? 'Method not allowed');
        case 408:
          return RequestTimeoutException(errorMessage ?? 'Request timeout');
        case 422:
          return InvalidInputException(errorMessage ?? 'Invalid input data');
        case 429:
          return TooManyRequestsException(errorMessage ?? 'Too many requests');
        case 500:
          return InternalServerErrorException(errorMessage ?? 'Internal server error');
        case 502:
          return ServiceUnavailableException(errorMessage ?? 'Bad gateway');
        case 503:
          return ServiceUnavailableException(errorMessage ?? 'Service unavailable');
        case 504:
          return RequestTimeoutException(errorMessage ?? 'Gateway timeout');
        default:
          if (statusCode >= 400 && statusCode < 500) {
            return BadRequestException(errorMessage ?? 'Client error: $statusCode');
          }
          return InternalServerErrorException(errorMessage ?? 'Server error: $statusCode');
      }
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return RequestTimeoutException(error.message ?? 'Request timeout');
      case DioExceptionType.badResponse:
        return FetchDataException(error.message ?? 'Bad response from server');
      case DioExceptionType.cancel:
        return const FetchDataException('Request cancelled');
      case DioExceptionType.connectionError:
        return NoInternetException(error.message ?? 'No internet connection');
      case DioExceptionType.badCertificate:
        return BadRequestException(error.message ?? 'SSL certificate error');
      case DioExceptionType.unknown:
        return FetchDataException(error.message ?? 'Unknown error occurred');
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
      } else if (data is String) {
        return data;
      }
    } catch (_) {
      return null;
    }

    return null;
  }

  Future<dynamic> sendMultipartRequest({
    required String url,
    Map<String, dynamic>? fields,
    List<FileUploadModel>? files,
    bool isAuthRequired = false,
    String? authToken,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      FormData formData = FormData();

      if (fields != null) {
        fields.forEach((key, value) {
          formData.fields.add(MapEntry(key, value.toString()));
        });
      }

      if (files != null && files.isNotEmpty) {
        for (var fileModel in files) {
          File file = File(fileModel.filePath);

          if (!await file.exists()) {
            throw Exception('File not found: ${fileModel.filePath}');
          }

          String fileName = fileModel.fileName ?? file.path.split('/').last;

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

      Options requestOptions = Options(
        headers: {
          if (isAuthRequired && authToken != null)
            "Authorization": "Bearer $authToken",
        },
      );

      Response response = await dio.post(
        url,
        data: formData,
        options: requestOptions,
        onSendProgress: onSendProgress,
      );

      return response.data;
    } on DioException catch (error) {
      throw _handleDioError(error);
    } catch (error) {
      rethrow;
    }
  }

  Future<dynamic> uploadSingleFile({
    required String url,
    required String fieldName,
    required String filePath,
    Map<String, dynamic>? additionalFields,
    bool isAuthRequired = false,
    String? authToken,
    ProgressCallback? onSendProgress,
  }) async {
    return sendMultipartRequest(
      url: url,
      fields: additionalFields,
      files: [FileUploadModel(fieldName: fieldName, filePath: filePath)],
      isAuthRequired: isAuthRequired,
      authToken: authToken,
      onSendProgress: onSendProgress,
    );
  }

  Future<dynamic> uploadMultipleFiles({
    required String url,
    required String fieldName,
    required List<String> filePaths,
    Map<String, dynamic>? additionalFields,
    bool isAuthRequired = false,
    String? authToken,
    ProgressCallback? onSendProgress,
  }) async {
    return sendMultipartRequest(
      url: url,
      fields: additionalFields,
      files: filePaths
          .map((path) => FileUploadModel(fieldName: fieldName, filePath: path))
          .toList(),
      isAuthRequired: isAuthRequired,
      authToken: authToken,
      onSendProgress: onSendProgress,
    );
  }

  @Deprecated(
    'Use sendMultipartRequest, uploadSingleFile, or uploadMultipleFiles instead',
  )
  Future<dynamic> multiPartRequest({
    required String url,
    required Object requestBody,
    bool isAuthRequired = false,
    String? authToken,
  }) async {
    Options requestOptions = Options(
      headers: {
        if (isAuthRequired && authToken != null)
          "Authorization": "Bearer $authToken",
      },
    );

    try {
      Response response = await dio.post(
        url,
        data: requestBody,
        options: requestOptions,
      );
      return response.data;
    } on DioException catch (error) {
      throw _handleDioError(error);
    } catch (error) {
      throw FetchDataException(error.toString());
    }
  }
}

class FileUploadModel {
  final String fieldName;
  final String filePath;
  final String? fileName;
  final MediaType? contentType;

  FileUploadModel({
    required this.fieldName,
    required this.filePath,
    this.fileName,
    this.contentType,
  });
}
