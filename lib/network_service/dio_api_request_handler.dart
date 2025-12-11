import 'package:dio/dio.dart';
import 'package:dio_network_request/network_service/dio_auth_interceptor.dart';
import 'package:dio_network_request/network_service/dio_error_handler.dart';
import 'package:dio_network_request/network_service/dio_request_model.dart';

class DioApiRequestHandler {
  final dio = Dio();

  DioApiRequestHandler._internal() {
    _initializeInterceptors();
  }

  void _initializeInterceptors() {
    dio.interceptors.add(AuthInterceptor(dio));
    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: true,
        error: true,
        logPrint: (obj) {
          print("📢 DIO LOG → $obj");
        },
      ),
    );
  }

  static final DioApiRequestHandler instance = DioApiRequestHandler._internal();

  final Map<String, dynamic> defaultHeaders = {
    "Content-Type": "application/json",
  };

  Map<String, dynamic> customHeaders = {};

  void setCustomHeaders(Map<String, dynamic> headers) {
    customHeaders.addAll(headers);
  }

  dynamic networkRequest({required DioRequestModel requestModel}) async {
    try {
      dynamic headers = {...defaultHeaders, ...customHeaders};
      dynamic finalBody = requestModel.body ?? {};

      if (requestModel.files != null && requestModel.files!.isNotEmpty) {
        final formMap = <String, dynamic>{};

        if (requestModel.body != null) {
          formMap.addAll(requestModel.body!);
        }

        for (int i = 0; i < requestModel.files!.length; i++) {
          formMap["file$i"] = requestModel.files![i];
        }

        finalBody = FormData.fromMap(formMap);

        headers.remove("Content-Type");
      }
      final options = Options(
        headers: headers,
        extra: {"requireAccessToken": requestModel.requireAccessToken},
      );
      final queryParameters = requestModel.queryParameters ?? {};
      final url = requestModel.url;
      switch (requestModel.httpRequestType) {
        case HttpRequestType.get:
          return await dio.get(
            url,
            options: options,
            queryParameters: queryParameters,
          );
        case HttpRequestType.post:
          return await dio.post(
            url,
            data: finalBody,
            options: options,
            queryParameters: queryParameters,
          );
        case HttpRequestType.delete:
          return await dio.delete(url, data: finalBody, options: options);
        case HttpRequestType.put:
          return await dio.put(
            url,
            data: finalBody,
            queryParameters: queryParameters,
            options: options,
          );
        case HttpRequestType.patch:
          return await dio.patch(url, data: finalBody, options: options);
      }
    } catch (e, stack) {
      DioErrorHandler.instance.handleError(exception: e, stack: stack);
    }
  }
}
