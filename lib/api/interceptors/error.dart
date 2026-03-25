import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio_calls/core/enums/error_type_enums.dart' show ErrorType;
import 'package:dio_calls/core/exception/api_exception.dart';
import 'package:dio_calls/core/exception_message/exception_message.dart';

class ExceptionInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    String message = ExceptionMessage.unknown;

    ErrorType errorType = ErrorType.server;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = ExceptionMessage.timeout;
        errorType = ErrorType.timedOut;
        break;

      case DioExceptionType.connectionError:
        if (err.error is SocketException) {
          message = ExceptionMessage.noInternet;
          errorType = ErrorType.noNetwork;
        }
        break;

      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        message = _handleStatusCode(
          err.response?.statusCode,
          err.response?.data,
        );
        if (statusCode != null && statusCode >= 500) {
          errorType = ErrorType.server;
        } else {
          errorType = ErrorType.badResponse;
        }
        break;

      default:
        errorType = ErrorType.unexpected;
        message = err.message ?? message;
        break;
    }

    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        error: ApiException(errorType: errorType, message: message),
      ),
    );
  }

  String _handleStatusCode(int? statusCode, dynamic data) {
    const defaultMessage = ExceptionMessage.unknown;

    if (data == null) return defaultMessage;

    if (data is Map<String, dynamic>) {
      return (data['message'] ??
              data['error'] ??
              data['detail'] ??
              defaultMessage)
          .toString()
          .trim();
    }

    if (data is String) {
      final value = data.trim();

      if (value.contains("<html") || value.contains("<!DOCTYPE")) {
        return defaultMessage;
      }

      if (value.length > 200) {
        return defaultMessage;
      }

      return value.isNotEmpty ? value : defaultMessage;
    }

    return defaultMessage;
  }
}
