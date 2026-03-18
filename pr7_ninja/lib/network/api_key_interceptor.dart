import 'package:dio/dio.dart';

import 'api_constants.dart';

class ApiKeyInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers[ApiConstants.apiKeyHeader] = ApiConstants.apiKey;
    handler.next(options);
  }
}
