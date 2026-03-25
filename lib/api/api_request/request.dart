import '../enums/enums.dart';

class ApiRequest {
  final String url;
  final HttpRequestType httpRequestType;
  final Map<String, dynamic>? body;
  final Map<String, dynamic>? queryParameters;
  final List<dynamic>? files;
  final bool? requireAccessToken;
  final String? tokenRefreshUrl;

  ApiRequest({
    required this.url,
    required this.httpRequestType,
    this.body,
    this.queryParameters,
    this.files,
    this.requireAccessToken = false,
    this.tokenRefreshUrl,
  });
}
