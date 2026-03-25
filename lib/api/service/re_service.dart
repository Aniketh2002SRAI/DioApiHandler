import '../api_request/request.dart';
import '../exception/exception.dart';

abstract class ApiRequestHandlerAbstract {
  Future<Either<ApiException, Response>> request({
    required ApiRequest requestModel,
  });
}
