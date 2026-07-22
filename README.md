# dio_api_handler

A lightweight Flutter package for making Dio API calls with a shared service,
token injection, refresh-token handling, and normalized API exceptions.

## Features

- Central `ApiService` interface with a Dio-backed `ApiServiceImpl`
- GET, POST, PUT, PATCH, and DELETE request support
- Per-request headers, body, query parameters, response type, and file upload data
- Optional bearer token injection for protected requests
- Refresh-token retry flow for `401` responses
- Normalized failures through `ApiException` and `ErrorType`

## Installation

Add the package to your `pubspec.yaml`.

```yaml
dependencies:
  dio_api_handler:
    path: ../DioApiHandler
```

Then import the public API:

```dart
import 'package:dio_api_handler/dio_calls.dart';
```

## Token Store

Implement `TokenStore` in your app so the package can read, save, and clear
tokens.

```dart
class AppTokenStore implements TokenStore {
  String? _accessToken;
  String? _refreshToken;

  @override
  Future<String?> getAccessToken() async => _accessToken;

  @override
  Future<String?> getRefreshToken() async => _refreshToken;

  @override
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  @override
  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
  }
}
```

## Usage

Create the API service once and reuse it.

```dart
final apiService = ApiServiceImpl(
  tokenStore: AppTokenStore(),
  timeoutConfig: ApiConfig.defaultConfig(),
  refreshConfig: const RefreshConfig(
    refreshUrl: 'https://api.example.com/auth/refresh',
  ),
  onUnauthorized: () async {
    // Navigate to login, clear app state, or show a session-expired screen.
  },
);
```

Make a request with `ApiRequest`.

```dart
final result = await apiService.request(
  requestModel: ApiRequest(
    url: 'https://api.example.com/users',
    httpRequestType: HttpRequestType.getRequest,
    requireAccessToken: true,
    queryParameters: {'page': 1},
  ),
);

result.fold(
  ifLeft: (error) {
    print(error.errorType);
    print(error.message);
  },
  ifRight: (response) {
    print(response.data);
  },
);
```

## Request Body And Headers

```dart
final result = await apiService.request(
  requestModel: ApiRequest(
    url: 'https://api.example.com/profile',
    httpRequestType: HttpRequestType.putRequest,
    requireAccessToken: true,
    headers: {'Accept': 'application/json'},
    body: {
      'name': 'Alex',
      'email': 'alex@example.com',
    },
  ),
);
```

## File Upload

Pass file entries through `files`. Values can be Dio `MultipartFile` instances
or file-like objects with a `path` field.

```dart
final result = await apiService.request(
  requestModel: ApiRequest(
    url: 'https://api.example.com/avatar',
    httpRequestType: HttpRequestType.postRequest,
    requireAccessToken: true,
    body: {'type': 'profile'},
    files: [
      {'avatar': await MultipartFile.fromFile('/path/to/avatar.png')},
    ],
  ),
);
```

## Errors

Failed requests return `Left<ApiException>`.

```dart
result.fold(
  ifLeft: (error) {
    switch (error.errorType) {
      case ErrorType.noNetwork:
        break;
      case ErrorType.timedOut:
        break;
      case ErrorType.unauthorized:
        break;
      default:
        break;
    }
  },
  ifRight: (response) {},
);
```

## Public Exports

The package entry point is `package:dio_api_handler/dio_calls.dart`.
