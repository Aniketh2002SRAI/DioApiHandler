import 'package:dio/dio.dart';
import 'package:dio_network_request/network_service/dio_api_request_handler.dart';
import 'package:dio_network_request/network_service/dio_request_model.dart'
    show DioRequestModel, HttpRequestType;

import 'dio_token_store.dart';

class AuthInterceptor extends Interceptor {
  final Dio dio;
  bool _isRefreshing = false;

  AuthInterceptor(this.dio);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final requireToken = options.extra["requireAccessToken"] ?? true;
    if (requireToken && TokenStore.accessToken != null) {
      options.headers["Authorization"] = "Bearer ${TokenStore.accessToken}";
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      if (_isRefreshing) {
        return handler.reject(err);
      }

      _isRefreshing = true;

      try {
        final newToken = await _refreshToken();

        // Retry the failed request ONCE
        final RequestOptions failedRequest = err.requestOptions;
        failedRequest.headers["Authorization"] = "Bearer $newToken";

        final retryResponse = await dio.fetch(failedRequest);
        return handler.resolve(retryResponse);
      } catch (e) {
        await TokenStore.clear();
        return handler.resolve(
          Response(
            requestOptions: err.requestOptions,
            statusCode: 200,
            data: null,
          ),
        );
      } finally {
        _isRefreshing = false;
      }
    }

    super.onError(err, handler);
  }

  Future<String> _refreshToken() async {
    if (TokenStore.refreshToken == null) {
      throw Exception("No refresh token available");
    }

    final response = await DioApiRequestHandler.instance.networkRequest(
      requestModel: DioRequestModel(
        httpRequestType: HttpRequestType.post,
        url: "",
        queryParameters: {},
        body: {"refreshToken": TokenStore.refreshToken},
        files: null,
        requireAccessToken: false,
      ),
    );

    final newAccess = response.data["accessToken"];
    final newRefresh = response.data["refreshToken"];

    await TokenStore.saveTokens(newAccess, newRefresh);

    return newAccess;
  }
}
