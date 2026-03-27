import 'package:dart_either/dart_either.dart';
import 'package:dio/dio.dart';

import '../model/api_request/request.dart';
import '../exception/exception.dart';

abstract class ApiService {
  Future<Either<ApiException, Response>> request({
    required ApiRequest requestModel,
  });
}
