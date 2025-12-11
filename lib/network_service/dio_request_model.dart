import 'package:dio/dio.dart';

class DioRequestModel {
  final HttpRequestType httpRequestType;
  final String url;
  final Map<String, dynamic>? body;
  final Map<String, dynamic>? queryParameters;
  final List<MultipartFile>? files;
  final bool requireAccessToken;

  DioRequestModel({
    required this.httpRequestType,
    required this.url,
    required this.body,
    required this.queryParameters,
    required this.files,
    required this.requireAccessToken,
  });
}

enum HttpRequestType { get, post, put, delete, patch }
