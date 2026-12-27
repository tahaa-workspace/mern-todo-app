import 'package:dio/dio.dart';

class AppException implements Exception {
  final String message;
  final bool isNetworkError;
  final int? statusCode;

  const AppException(
    this.message, {
    this.isNetworkError = false,
    this.statusCode,
  });

  @override
  String toString() => message;
}

class ErrorMapper {
  ErrorMapper._();

  static AppException fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const AppException(
          'Request timed out. Check that the backend server is running.',
          isNetworkError: true,
        );
      case DioExceptionType.connectionError:
        return const AppException(
          'Cannot reach server. Verify the API URL in Settings.',
          isNetworkError: true,
        );
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final data = e.response?.data;
        String detail = 'Server error ($status)';
        if (data is Map && data['detail'] is String) {
          detail = data['detail'] as String; // FastAPI's error field
        } else if (data is Map && data['message'] is String) {
          detail = data['message'] as String;
        }
        return AppException(detail, statusCode: status);
      case DioExceptionType.cancel:
        return const AppException('Request cancelled.');
      default:
        return AppException(
          e.message ?? 'Unexpected network error occurred.',
          isNetworkError: true,
        );
    }
  }
}
