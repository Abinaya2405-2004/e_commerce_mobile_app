import 'package:dio/dio.dart';

import 'api_endpoints.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: ApiEndpoints.baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
              sendTimeout: const Duration(seconds: 15),
              headers: const {'Accept': 'application/json'},
            ),
          );

  final Dio _dio;

  Future<dynamic> get(String path) => _request(() => _dio.get<dynamic>(path));

  Future<dynamic> post(String path, {required Object data}) =>
      _request(() => _dio.post<dynamic>(path, data: data));

  Future<dynamic> _request(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return response.data;
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      final message = switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => 'The request timed out.',
        DioExceptionType.connectionError =>
          'Unable to connect. Check your internet connection.',
        _ =>
          statusCode == null
              ? 'The service is temporarily unavailable.'
              : 'The service returned an error ($statusCode).',
      };
      throw ApiException(message, statusCode: statusCode);
    }
  }
}
