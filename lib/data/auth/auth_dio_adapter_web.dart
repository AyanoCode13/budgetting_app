import 'package:dio/browser.dart';
import 'package:dio/dio.dart';

/// Enable credentialed cross-origin requests so Managed Better Auth can set
/// and send HttpOnly session cookies (Set-Cookie is not readable from JS).
void configureAuthDio(Dio dio) {
  final adapter = BrowserHttpClientAdapter();
  adapter.withCredentials = true;
  dio.httpClientAdapter = adapter;
}
