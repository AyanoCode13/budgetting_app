import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../auth/token_storage.dart';

typedef JwtRefresher = Future<String?> Function();

class DataApiClient {
  DataApiClient({
    required String baseUrl,
    required TokenStorage tokenStorage,
    required JwtRefresher refreshJwt,
    Dio? dio,
  })  : _tokenStorage = tokenStorage,
        _refreshJwt = refreshJwt,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: _normalizeBase(baseUrl),
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                  'Prefer': 'return=representation',
                },
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final jwt = await _tokenStorage.readJwt();
          if (jwt != null && jwt.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $jwt';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode != 401) {
            return handler.next(_asDataApiError(error));
          }
          final refreshed = await _refreshJwt();
          if (refreshed == null || refreshed.isEmpty) {
            return handler.next(_asDataApiError(error));
          }
          final opts = error.requestOptions;
          opts.headers['Authorization'] = 'Bearer $refreshed';
          try {
            final response = await _dio.fetch(opts);
            return handler.resolve(response);
          } catch (_) {
            return handler.next(_asDataApiError(error));
          }
        },
      ),
    );
  }

  static DioException _asDataApiError(DioException error) {
    final status = error.response?.statusCode;
    final path = error.requestOptions.uri.path;
    final body = error.response?.data;
    var detail = '';
    if (body is Map && body['message'] != null) {
      detail = ' ${body['message']}';
    } else if (body is Map && body['hint'] != null) {
      detail = ' ${body['hint']}';
    }
    if (kDebugMode) {
      debugPrint('DataApi ${error.requestOptions.method} $path -> $status$detail');
    }
    final message = status == 404
        ? 'Data API 404 on $path.$detail '
            'Apply db/migrations in the Neon SQL Editor, then Refresh schema cache.'
        : 'Data API ${status ?? 'error'} on $path.$detail';
    return DioException(
      requestOptions: error.requestOptions,
      response: error.response,
      type: error.type,
      error: DataApiException(message),
      message: message,
    );
  }

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final JwtRefresher _refreshJwt;

  Future<List<Map<String, dynamic>>> get(
    String table, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/$table',
        queryParameters: query,
      );
      return _asMapList(response.data);
    } on DioException catch (e) {
      throw _toDataApiException(e);
    }
  }

  Future<Map<String, dynamic>> getSingle(
    String table, {
    Map<String, dynamic>? query,
  }) async {
    final rows = await get(table, query: query);
    if (rows.isEmpty) {
      throw DataApiException('No row found in $table.');
    }
    return rows.first;
  }

  Future<List<Map<String, dynamic>>> insert(
    String table,
    Object body,
  ) async {
    try {
      final response = await _dio.post<List<dynamic>>(
        '/$table',
        data: body,
        options: Options(
          headers: const {'Prefer': 'return=representation'},
        ),
      );
      return _asMapList(response.data);
    } on DioException catch (e) {
      throw _toDataApiException(e);
    }
  }

  /// Insert or update on conflict ([onConflict] column, usually `id`).
  Future<List<Map<String, dynamic>>> upsert(
    String table,
    Object body, {
    String onConflict = 'id',
  }) async {
    try {
      final response = await _dio.post<List<dynamic>>(
        '/$table',
        data: body,
        queryParameters: {'on_conflict': onConflict},
        options: Options(
          headers: const {
            'Prefer': 'resolution=merge-duplicates,return=representation',
          },
        ),
      );
      return _asMapList(response.data);
    } on DioException catch (e) {
      throw _toDataApiException(e);
    }
  }

  Future<List<Map<String, dynamic>>> update(
    String table, {
    required Map<String, dynamic> query,
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await _dio.patch<List<dynamic>>(
        '/$table',
        queryParameters: query,
        data: body,
        options: Options(
          headers: const {'Prefer': 'return=representation'},
        ),
      );
      return _asMapList(response.data);
    } on DioException catch (e) {
      throw _toDataApiException(e);
    }
  }

  Future<void> delete(
    String table, {
    required Map<String, dynamic> query,
  }) async {
    try {
      await _dio.delete<void>(
        '/$table',
        queryParameters: query,
      );
    } on DioException catch (e) {
      throw _toDataApiException(e);
    }
  }

  static DataApiException _toDataApiException(DioException e) {
    final err = e.error;
    if (err is DataApiException) return err;
    return DataApiException(e.message ?? e.toString());
  }

  static String _normalizeBase(String baseUrl) {
    var url = baseUrl.trim();
    if (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  List<Map<String, dynamic>> _asMapList(List<dynamic>? data) {
    if (data == null) return const [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
}

class DataApiException implements Exception {
  DataApiException(this.message);
  final String message;

  @override
  String toString() => message;
}
