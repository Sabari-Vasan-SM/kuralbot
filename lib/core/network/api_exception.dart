import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isNetworkError;

  const ApiException({
    required this.message,
    this.statusCode,
    this.isNetworkError = false,
  });

  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          message: 'Connection timed out. Please try again.',
          isNetworkError: true,
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'No internet connection. Please check your network.',
          isNetworkError: true,
        );
      case DioExceptionType.cancel:
        return const ApiException(
          message: 'Request was cancelled.',
          isNetworkError: false,
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'Secure connection failed due to an invalid certificate.',
          isNetworkError: true,
        );
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final serverMessage = _extractErrorMessage(e.response?.data);
        switch (statusCode) {
          case 400:
            return ApiException(
              message: serverMessage ?? 'Invalid request parameters.',
              statusCode: statusCode,
            );
          case 404:
            return ApiException(
              message: serverMessage ?? 'Requested Kural or resource was not found.',
              statusCode: statusCode,
            );
          case 500:
          case 502:
          case 503:
          case 504:
            return ApiException(
              message: serverMessage ?? 'Server error. Please try again later.',
              statusCode: statusCode,
            );
          default:
            return ApiException(
              message: serverMessage ??
                  'Unexpected server response (${statusCode ?? 'unknown'}).',
              statusCode: statusCode,
            );
        }
      case DioExceptionType.unknown:
        return ApiException(
          message: e.message ?? 'An unexpected network error occurred.',
          isNetworkError: true,
        );
    }
  }

  static String? _extractErrorMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final error = data['error'];
      if (error is String && error.isNotEmpty) {
        return error;
      }
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }
    return null;
  }

  @override
  String toString() =>
      'ApiException(message: $message, statusCode: $statusCode, isNetworkError: $isNetworkError)';
}
