import 'package:dio/dio.dart';

class DioErrorHandler {
  DioErrorHandler._internal();

  static final DioErrorHandler instance = DioErrorHandler._internal();

  String handleError({required dynamic exception, required dynamic stack}) {
    if (exception is DioException) {
      return _extractMessage(exception: exception);
    }

    return "Unexpected error";
  }

  static String _extractMessage({required DioException exception}) {
    if (exception.type == DioExceptionType.connectionTimeout ||
        exception.type == DioExceptionType.receiveTimeout ||
        exception.type == DioExceptionType.sendTimeout) {
      return "Connection timed out. Please try again.";
    }

    if (exception.type == DioExceptionType.connectionError) {
      return "No internet connection.";
    }

    if (exception.type == DioExceptionType.badResponse) {
      return _getServerMessage(exception);
    }

    if (exception.type == DioExceptionType.cancel) {
      return "Request was cancelled.";
    }

    return exception.message ?? "Something went wrong.";
  }

  static String _getServerMessage(DioException e) {
    final data = e.response?.data;

    if (data is Map && data["message"] != null) {
      return data["message"].toString();
    }

    if (data is Map && data["error"] != null) {
      return data["error"].toString();
    }

    if (data is String) {
      final lower = data.toLowerCase();

      if (lower.startsWith("<html") || lower.contains("<body")) {
        return "Something went wrong. Please try again later.";
      }

      if (lower.contains("error") || lower.contains("failed")) {
        return data;
      }

      return "Unexpected server error.";
    }

    return "Something went wrong. Please try again.";
  }
}
