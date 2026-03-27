import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio_api_handler/api/enums/enums.dart';

class ApiRequest {
  final String url;
  final HttpRequestType httpRequestType;
  final Map<String, dynamic>? body;
  final Map<String, dynamic>? queryParameters;
  final List<Map<String, File>>? files;
  final bool? requireAccessToken;
  final String? tokenRefreshUrl;
  final ResponseType? responseType;

  ApiRequest({
    required this.url,
    required this.httpRequestType,
    this.body,
    this.queryParameters,
    this.files,
    this.requireAccessToken = false,
    this.tokenRefreshUrl,
    this.responseType,
  });
}
