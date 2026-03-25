import 'package:dio/dio.dart';
import 'package:dio_calls/core/service/token_store.dart';

class AuthInterceptor extends QueuedInterceptor {
  final Dio dio;
  final Dio refreshDio;
  final TokenStore tokenStore;

  bool _isRefreshing = false;

  AuthInterceptor({
    required this.dio,
    required this.refreshDio,
    required this.tokenStore,
  });

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final requireToken = options.extra["requireAccessToken"] ?? false;

    if (requireToken) {
      final token = await tokenStore.getAccessToken();

      if (token != null) {
        options.headers["Authorization"] = "Bearer $token";
      }
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final requestOptions = err.requestOptions;
    final requireToken = requestOptions.extra["requireAccessToken"] ?? false;

    if (err.response?.statusCode == 401 && requireToken) {
      if (_isRefreshing) {
        await Future.doWhile(() async {
          await Future.delayed(const Duration(milliseconds: 100));
          return _isRefreshing;
        });
      }

      final refreshUrl = requestOptions.extra["tokenRefreshUrl"];
      if (refreshUrl == null) {
        return handler.next(err);
      }

      try {
        _isRefreshing = true;

        await _refreshToken(refreshUrl);

        final newToken = await tokenStore.getAccessToken();

        if (newToken != null) {
          requestOptions.headers["Authorization"] = "Bearer $newToken";
        }

        final response = await dio.fetch(requestOptions);
        return handler.resolve(response);
      } catch (e) {
        await tokenStore.clear();
        return handler.next(err);
      } finally {
        _isRefreshing = false;
      }
    }

    handler.next(err);
  }

  Future<void> _refreshToken(String refreshUrl) async {
    final refreshToken = await tokenStore.getRefreshToken();

    if (refreshToken == null) {
      throw Exception("No refresh token");
    }

    final response = await refreshDio.post(
      refreshUrl,
      data: {"refreshToken": refreshToken},
    );

    final data = response.data;

    final newAccess = data["accessToken"];
    final newRefresh = data["refreshToken"];

    await tokenStore.saveTokens(newAccess, newRefresh);
  }
}
