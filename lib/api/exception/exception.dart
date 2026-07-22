import 'package:dio_api_handler/api/enums/enums.dart';

class ApiException {
  ErrorType errorType;
  String? message;
  Object? cause;

  ApiException({required this.errorType, required this.message, this.cause});

  @override
  String toString() {
    return 'ApiException(errorType: $errorType, message: $message, cause: $cause)';
  }
}
