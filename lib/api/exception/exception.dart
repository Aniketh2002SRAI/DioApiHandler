import '../enums/enums.dart';

class ApiException {
  ErrorType errorType;
  String? message;

  ApiException({required this.errorType, required this.message});
}
